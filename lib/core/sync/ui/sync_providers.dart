import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import 'sync_state_bar.dart';

/// Live sync state for the shell: it flushes the queue in the background and
/// publishes what the bar needs.
final syncSnapshotProvider =
    NotifierProvider<SyncSnapshotNotifier, SyncSnapshot>(
      SyncSnapshotNotifier.new,
    );

class SyncSnapshotNotifier extends Notifier<SyncSnapshot> {
  @override
  SyncSnapshot build() {
    Future.microtask(refresh);
    return const SyncSnapshot();
  }

  Future<void> refresh() async {
    final sync = ref.read(servicesProvider).sync;
    final pending = await sync.pendingOrders() + await sync.pendingOutbox();
    final failed = await sync.failedOrders();
    if (!ref.mounted) return;
    state = SyncSnapshot(
      online: sync.online,
      pending: pending,
      failed: failed.length,
      lastSyncedAt: sync.lastSyncedAt,
    );
  }

  /// Flush now, showing the working state while it runs.
  Future<void> flush() async {
    final sync = ref.read(servicesProvider).sync;
    if (state.syncing) return;
    state = SyncSnapshot(
      online: state.online,
      pending: state.pending,
      failed: state.failed,
      syncing: true,
      lastSyncedAt: state.lastSyncedAt,
    );
    final outcome = await sync.flush();
    await refresh();
    if (!ref.mounted) return;
    state = SyncSnapshot(
      online: outcome.online,
      pending: state.pending,
      failed: state.failed,
      lastSyncedAt: sync.lastSyncedAt,
    );
  }

  Future<List<({String label, String reason})>> failures() async {
    final sync = ref.read(servicesProvider).sync;
    final rows = await sync.failedOrders();
    return [
      for (final row in rows)
        (
          label: row.realNumber ?? row.tempNumber,
          reason: row.lastError ?? 'رفض السيرفر الطلب دون توضيح السبب.',
        ),
    ];
  }
}

/// The shell's live sync line: shows the snapshot, flushes on demand, and opens
/// the failure list so a refusal is never invisible.
class SyncStateBarHost extends ConsumerWidget {
  const SyncStateBarHost({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(syncSnapshotProvider);
    return SyncStateBar(
      snapshot: snapshot,
      onRetry: () => ref.read(syncSnapshotProvider.notifier).flush(),
      onShowFailures: () async {
        final notifier = ref.read(syncSnapshotProvider.notifier);
        final failures = await notifier.failures();
        if (!context.mounted) return;
        await showModalBottomSheet<void>(
          context: context,
          backgroundColor: Colors.transparent,
          builder: (context) => SyncFailuresSheet(
            failures: failures,
            onRetry: (_) => notifier.flush(),
          ),
        );
      },
    );
  }
}
