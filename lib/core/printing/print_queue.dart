import 'dart:async';
import 'dart:typed_data';

import '../diag/trace.dart';
import 'receipt.dart';
import 'transports_platform.dart';

class _PendingJob {
  _PendingJob(this.target, this.bytes);

  final PrinterTarget target;
  final Uint8List bytes;
  final DateTime queuedAt = DateTime.now();
}

class PrintQueue {
  static const _retryEvery = Duration(seconds: 20);
  // A ticket older than this is stale for the kitchen, so it is dropped instead of printed late.
  static const _giveUpAfter = Duration(minutes: 30);

  final _pending = <_PendingJob>[];
  Timer? _timer;

  int get pending => _pending.length;

  Future<void> send(PrinterTarget target, Uint8List bytes) async {
    try {
      await transportFor(target.connection).send(target, bytes);
    } catch (_) {
      _pending.add(_PendingJob(target, bytes));
      _timer ??= Timer.periodic(_retryEvery, (_) => _retry());
      rethrow;
    }
  }

  Future<void> _retry() async {
    for (final job in List.of(_pending)) {
      if (DateTime.now().difference(job.queuedAt) > _giveUpAfter) {
        _pending.remove(job);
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
    if (_pending.isEmpty) {
      _timer?.cancel();
      _timer = null;
    }
  }
}

// SUMMARY
// Holds print jobs whose printer did not answer and resends them every 20
// seconds, dropping any job still unprinted after 30 minutes.
