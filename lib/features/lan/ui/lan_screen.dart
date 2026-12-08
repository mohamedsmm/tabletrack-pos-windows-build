import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/lan/lan_models.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../controllers/lan_controller.dart';

class LanScreen extends ConsumerWidget {
  const LanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final state = ref.watch(lanProvider);
    final controller = ref.read(lanProvider.notifier);
    return Panel(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('الأجهزة على الشبكة', style: T.h1.copyWith(color: p.t1)),
          const SizedBox(height: 4),
          Text(
            'جهاز واحد يكون الرئيسي، وباقي الأجهزة في المطعم تتصل به على نفس الشبكة بدون إنترنت.',
            style: T.small.copyWith(color: p.t4),
          ),
          const SizedBox(height: 16),
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(state.error!, style: T.small.copyWith(color: p.bad)),
            ),
          Expanded(
            child: switch (state.config.role) {
              LanRole.hub => _hub(p, state, controller),
              LanRole.client => _client(p, state, controller),
              LanRole.none => _choose(p, state, controller),
            },
          ),
        ],
      ),
    );
  }

  Widget _choose(Palette p, LanState state, LanController controller) {
    return ListView(
      children: [
        PrimaryButton(
          label: 'اجعل هذا الجهاز الرئيسي',
          expand: true,
          onTap: state.busy ? null : controller.becomeHub,
        ),
        const SizedBox(height: 10),
        GhostButton(
          label: state.searching ? 'جارٍ البحث…' : 'البحث عن الجهاز الرئيسي',
          expand: true,
          onTap: state.searching ? null : controller.search,
        ),
        const SizedBox(height: 12),
        for (final hub in state.found)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: CardBox(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(hub.name, style: T.label.copyWith(color: p.t1)),
                        Text(hub.address, style: T.tiny.copyWith(color: p.t4)),
                      ],
                    ),
                  ),
                  SoftButton(
                    label: 'اتصال',
                    height: 36,
                    onTap: state.busy ? null : () => controller.join(hub),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _hub(Palette p, LanState state, LanController controller) {
    return ListView(
      children: [
        CardBox(
          child: Text(
            'هذا الجهاز هو الرئيسي. الأجهزة الجديدة تظهر هنا بعد أن تبحث عنه، وتعمل بعد الموافقة.',
            style: T.small.copyWith(color: p.t3, height: 1.6),
          ),
        ),
        if (state.pendingUploads > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '${state.pendingUploads} عملية محفوظة على الجهاز وستُرفع إلى السيرفر عند عودة الاتصال.',
              style: T.small.copyWith(color: p.t3),
            ),
          ),
        for (final refused in state.refusedUploads)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'رفض السيرفر: ${refused['method']} ${refused['path']} — ${refused['message']}',
              style: T.tiny.copyWith(color: p.bad),
            ),
          ),
        const SizedBox(height: 12),
        if (state.devices.isEmpty)
          Text('لا توجد أجهزة متصلة بعد.', style: T.small.copyWith(color: p.t5)),
        for (final device in state.devices.where((device) => device.status != 'removed'))
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: CardBox(
              child: Row(
                children: [
                  Icon(
                    Icons.circle,
                    size: 10,
                    color: device.isOnline ? p.good : p.t5,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(device.alias, style: T.label.copyWith(color: p.t1)),
                        Text(
                          '${device.isApproved ? 'يعمل' : 'بانتظار الموافقة'} · ${device.address ?? ''}',
                          style: T.tiny.copyWith(color: p.t4),
                        ),
                      ],
                    ),
                  ),
                  if (!device.isApproved)
                    SoftButton(
                      label: 'موافقة',
                      height: 34,
                      onTap: () => controller.approve(device.deviceId),
                    ),
                  const SizedBox(width: 6),
                  SoftButton(
                    label: 'حذف',
                    height: 34,
                    onTap: () => controller.remove(device.deviceId),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        GhostButton(label: 'إيقاف الجهاز الرئيسي', expand: true, onTap: controller.leave),
      ],
    );
  }

  Widget _client(Palette p, LanState state, LanController controller) {
    final label = switch (state.hubStatus) {
      'approved' => 'متصل ويعمل',
      'pending' => 'بانتظار موافقة الجهاز الرئيسي',
      'removed' => 'تم حذف هذا الجهاز من الجهاز الرئيسي',
      'unreachable' => 'الجهاز الرئيسي غير متاح على الشبكة',
      _ => 'جارٍ التحقق…',
    };
    return ListView(
      children: [
        CardBox(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(state.config.hubName ?? '', style: T.label.copyWith(color: p.t1)),
              Text(state.config.hubAddress ?? '', style: T.tiny.copyWith(color: p.t4)),
              const SizedBox(height: 8),
              Text(
                label,
                style: T.small.copyWith(
                  color: state.hubStatus == 'approved' ? p.good : p.bad,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GhostButton(label: 'قطع الاتصال', expand: true, onTap: controller.leave),
      ],
    );
  }
}

// SUMMARY
// Local network settings page: lets a till become the main till or find and join one; on the
// main till it lists joined tills with online state to approve or remove, and on a branch till
// it shows the main till and whether this till is approved, pending, removed or unreachable.
