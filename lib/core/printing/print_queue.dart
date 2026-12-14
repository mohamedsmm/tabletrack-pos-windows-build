import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../diag/trace.dart';
import 'receipt.dart';
import 'transports_platform.dart';

class _PendingJob {
  _PendingJob(this.target, this.bytes, {DateTime? queuedAt})
    : queuedAt = queuedAt ?? DateTime.now();

  final PrinterTarget target;
  final Uint8List bytes;
  final DateTime queuedAt;

  Map<String, dynamic> toJson() => {
    'name': target.name,
    'connection': target.connection.name,
    'host': target.host,
    'port': target.port,
    'queueName': target.queueName,
    'filePath': target.filePath,
    'queuedAt': queuedAt.toIso8601String(),
    'bytes': base64Encode(bytes),
  };

  static _PendingJob? fromJson(Map<String, dynamic> json) {
    try {
      final connection = PrinterConnection.values.firstWhere(
        (value) => value.name == json['connection'],
        orElse: () => PrinterConnection.network,
      );
      final bytes = base64Decode(json['bytes']?.toString() ?? '');
      if (bytes.isEmpty) return null;
      return _PendingJob(
        PrinterTarget(
          name: json['name']?.toString() ?? 'طابعة',
          connection: connection,
          host: json['host']?.toString(),
          port: (json['port'] as num?)?.toInt() ?? 9100,
          queueName: json['queueName']?.toString(),
          filePath: json['filePath']?.toString(),
        ),
        Uint8List.fromList(bytes),
        queuedAt: DateTime.tryParse(json['queuedAt']?.toString() ?? ''),
      );
    } catch (error) {
      trace('print job could not be read back: $error');
      return null;
    }
  }
}

/// Where the jobs that have not printed yet are kept, so a till that is
/// restarted or loses power still has its tickets instead of dropping them.
abstract class PrintQueueStore {
  const PrintQueueStore();

  Future<List<Map<String, dynamic>>> load();

  Future<void> save(List<Map<String, dynamic>> jobs);
}

class PrintQueue {
  PrintQueue({this.store});

  static const _retryEvery = Duration(seconds: 20);
  // A ticket older than this is stale for the kitchen, so it is dropped instead of printed late.
  static const _giveUpAfter = Duration(minutes: 30);

  /// Null keeps the queue in memory only: the tests and the browser build.
  final PrintQueueStore? store;

  final _pending = <_PendingJob>[];
  Timer? _timer;
  bool _retrying = false;

  /// Jobs still waiting for their printer, and jobs given up on, for the bar that tells the cashier.
  final waiting = ValueNotifier<int>(0);
  final dropped = ValueNotifier<int>(0);

  void forgetDropped() => dropped.value = 0;

  /// Picks up what was still waiting when the app last closed.
  Future<void> restore() async {
    final store = this.store;
    if (store == null) return;
    final now = DateTime.now();
    for (final row in await store.load()) {
      final job = _PendingJob.fromJson(row);
      if (job == null) continue;
      if (now.difference(job.queuedAt) > _giveUpAfter) continue;
      _pending.add(job);
    }
    if (_pending.isNotEmpty) {
      waiting.value = _pending.length;
      _timer ??= Timer.periodic(_retryEvery, (_) => _retry());
      trace('print queue restored ${_pending.length} job(s)');
    }
  }

  Future<void> send(PrinterTarget target, Uint8List bytes) async {
    try {
      await transportFor(target.connection).send(target, bytes);
    } catch (_) {
      _pending.add(_PendingJob(target, bytes));
      _timer ??= Timer.periodic(_retryEvery, (_) => _retry());
      await _persist();
      rethrow;
    }
  }

  Future<void> _retry() async {
    // A round slower than the timer would otherwise start a second one and print a ticket twice.
    if (_retrying) return;
    _retrying = true;
    try {
      for (final job in List.of(_pending)) {
        if (DateTime.now().difference(job.queuedAt) > _giveUpAfter) {
          _pending.remove(job);
          dropped.value++;
          trace('print job for ${job.target.name} dropped after retries');
          continue;
        }
        try {
          await transportFor(job.target.connection).send(job.target, job.bytes);
          _pending.remove(job);
        } catch (error) {
          trace('print retry for ${job.target.name} failed: $error');
        }
      }
      await _persist();
      if (_pending.isEmpty) {
        _timer?.cancel();
        _timer = null;
      }
    } finally {
      _retrying = false;
    }
  }

  Future<void> _persist() async {
    waiting.value = _pending.length;
    final store = this.store;
    if (store == null) return;
    await store.save([for (final job in _pending) job.toJson()]);
  }
}

// SUMMARY
// Holds print jobs whose printer did not answer and resends them every 20
// seconds, one round at a time, dropping any job still unprinted after 30 minutes.
// It counts the waiting and dropped jobs for the cashier, and with a store the
// jobs outlive the process, so a restart during dinner rush no longer loses them.
