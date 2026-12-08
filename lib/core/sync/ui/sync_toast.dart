import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sync_providers.dart';
import 'sync_state_bar.dart';

/// The sync line as a toast: it reports for two seconds once everything is up,
/// and stays put while something is waiting or was refused. It sits in the
/// page's top band instead of floating over the menu grid, so it never covers a
/// card the cashier is about to tap.
class SyncToast extends ConsumerStatefulWidget {
  const SyncToast({super.key});

  @override
  ConsumerState<SyncToast> createState() => _SyncToastState();
}

class _SyncToastState extends ConsumerState<SyncToast> {
  Timer? _hide;
  bool _visible = false;
  ProviderSubscription<SyncSnapshot>? _sub;

  @override
  void initState() {
    super.initState();
    _sub = ref.listenManual<SyncSnapshot>(
      syncSnapshotProvider,
      (_, next) => _apply(next),
      fireImmediately: true,
    );
  }

  void _apply(SyncSnapshot snapshot) {
    final allUp =
        snapshot.online &&
        !snapshot.syncing &&
        snapshot.pending == 0 &&
        snapshot.failed == 0;
    _hide?.cancel();
    // Nothing to report: the header already says the till is connected, and a
    // bar here sat on top of the connection pill and the sync time.
    if (allUp) {
      if (_visible) setState(() => _visible = false);
      return;
    }
    if (!_visible) setState(() => _visible = true);
  }

  @override
  void dispose() {
    _hide?.cancel();
    _sub?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The trailing edge of the header strip is the one spot the pages leave
    // empty: the search field and the title both live on the other side.
    return PositionedDirectional(
      top: 52,
      end: 12,
      child: IgnorePointer(
        ignoring: !_visible,
        child: AnimatedOpacity(
          opacity: _visible ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: const SyncStateBarHost(),
        ),
      ),
    );
  }
}
