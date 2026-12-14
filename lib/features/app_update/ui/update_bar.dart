import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/diag/trace.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../data/app_updater.dart';

class UpdateBar extends ConsumerStatefulWidget {
  const UpdateBar({super.key});

  @override
  ConsumerState<UpdateBar> createState() => _UpdateBarState();
}

class _UpdateBarState extends ConsumerState<UpdateBar> {
  static const _every = Duration(hours: 3);

  Timer? _timer;
  AppRelease? _release;
  File? _installer;
  bool _hidden = false;
  bool _installing = false;

  @override
  void initState() {
    super.initState();
    if (!AppUpdater.supported) return;
    _check();
    _timer = Timer.periodic(_every, (_) => _check());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    if (_installer != null || !ref.read(connectivityProvider)) return;
    final updater = AppUpdater(ref.read(servicesProvider).api);
    try {
      final release = await updater.newerRelease();
      if (release == null) return;
      final installer = await updater.download(release);
      if (!mounted) return;
      setState(() {
        _release = release;
        _installer = installer;
      });
    } catch (error) {
      trace('update check failed: $error');
    }
  }

  Future<void> _install() async {
    final services = ref.read(servicesProvider);
    final notice = ref.read(noticeProvider.notifier);
    if (await services.sync.pendingOrders() + await services.sync.pendingOutbox() > 0) {
      notice.show('توجد عمليات لم تُرفع بعد إلى السيرفر. انتظر حتى تكتمل المزامنة ثم حدّث البرنامج.', isError: true);
      return;
    }
    setState(() => _installing = true);
    try {
      await AppUpdater(services.api).install(_installer!);
      notice.show('جارٍ التحديث. سيُغلق البرنامج ويُعاد فتحه تلقائيًا.', isSuccess: true);
    } catch (error) {
      notice.show(readableError(error), isError: true);
    }
    if (mounted) setState(() => _installing = false);
  }

  @override
  Widget build(BuildContext context) {
    final release = _release;
    if (release == null || _installer == null || (_hidden && !release.mandatory)) return const SizedBox.shrink();
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: CardBox(
        padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
        child: Row(children: [
          Icon(Icons.system_update_alt, color: release.mandatory ? p.bad : Palette.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(
                release.mandatory ? 'تحديث إجباري: الإصدار ${release.version}' : 'يوجد إصدار جديد ${release.version}',
                style: T.label.copyWith(color: p.t1),
              ),
              if (release.notes.isNotEmpty)
                Text(release.notes, maxLines: 1, overflow: TextOverflow.ellipsis, style: T.small.copyWith(color: p.t3)),
            ]),
          ),
          if (!release.mandatory) GhostButton(label: 'لاحقًا', height: 36, onTap: () => setState(() => _hidden = true)),
          const SizedBox(width: 6),
          PrimaryButton(label: 'تحديث الآن', height: 36, fontSize: 13, enabled: !_installing, onTap: _install),
        ]),
      ),
    );
  }
}

// SUMMARY
// The bar above every page that offers a downloaded newer version of the till. It checks at start-up
// and every few hours, refuses to install while orders or edits wait to sync, and cannot be hidden
// when the release is mandatory.
