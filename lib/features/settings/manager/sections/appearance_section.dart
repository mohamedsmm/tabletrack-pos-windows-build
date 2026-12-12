import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../core/session/session.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/widgets.dart';
import 'device_sync_section.dart';

class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final session = ref.watch(sessionProvider);
    final controller = ref.read(sessionProvider.notifier);
    void save(Session next) => controller.update(next);
    final current = session.accentColor ?? Palette.brand.toARGB32();

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardBox(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('لون الهوية', style: T.label.copyWith(color: p.t1)),
                const SizedBox(height: 2),
                Text('يظهر على الأزرار والعناصر المختارة في كل الشاشات، على هذا الجهاز.',
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final color in Palette.brandChoices)
                      _Swatch(
                        color: color,
                        selected: color.toARGB32() == current,
                        onTap: () => save(session.copyWith(accentColor: color.toARGB32())),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    PrimaryButton(label: 'معاينة', height: 40, fontSize: 13, onTap: () {}),
                    const SizedBox(width: 8),
                    SoftButton(label: 'زر مختار', height: 40, active: true, onTap: () {}),
                    const SizedBox(width: 8),
                    const StatusPill(label: 'حالة', tone: PillTone.accent, dot: true),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          CardBox(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
            child: Column(
              children: [
                SettingSwitchRow(
                  label: 'الوضع الليلي',
                  hint: 'خلفية داكنة تريح العين في الإضاءة الخافتة.',
                  value: session.themeDark,
                  onChanged: (value) => save(session.copyWith(themeDark: value)),
                ),
                SettingSwitchRow(
                  label: 'حركة هادئة',
                  hint: 'بدون حركة عند الضغط وتنقّل فوري بين الصفحات، للأجهزة البطيئة.',
                  value: session.calmMotion,
                  onChanged: (value) => save(session.copyWith(calmMotion: value)),
                ),
                SettingSwitchRow(
                  label: 'خط أكبر',
                  hint: 'يكبّر النصوص في كل الشاشات لقراءة أسهل.',
                  value: session.largeText,
                  onChanged: (value) => save(session.copyWith(largeText: value)),
                  last: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          CardBox(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
            child: SettingSwitchRow(
              label: 'العمل بدون إنترنت',
              hint: 'يوقف الاتصال بالسيرفر على هذا الجهاز. الطلبات تُحفظ على الجهاز (والجهاز الرئيسي إن وُجد) وتُرفع عند إيقاف هذا الخيار.',
              value: session.offlineTestMode,
              onChanged: (value) => setWorkOffline(ref, value),
              last: true,
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> setWorkOffline(WidgetRef ref, bool value) async {
  final controller = ref.read(sessionProvider.notifier);
  await controller.update(ref.read(sessionProvider).copyWith(offlineTestMode: value));
  ref.read(connectivityProvider.notifier).report(online: !value);
  ref.read(noticeProvider.notifier).show(
        value ? 'الجهاز يعمل بدون إنترنت. الطلبات تُحفظ على الجهاز.' : 'عاد الاتصال بالسيرفر. جارٍ رفع ما انتظر.',
        isSuccess: !value,
      );
  if (!value) await ref.read(servicesProvider).sync.flush();
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.selected, required this.onTap});

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Tappable(
      onTap: onTap,
      pressedScale: 0.88,
      child: AnimatedContainer(
        duration: Motion.of(180),
        width: 44,
        height: 44,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: selected ? color : p.w10, width: selected ? 2.5 : 1),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: AnimatedOpacity(
            opacity: selected ? 1 : 0,
            duration: Motion.of(150),
            child: Icon(Icons.check, size: 18, color: color.computeLuminance() > 0.45 ? Colors.black : Colors.white),
          ),
        ),
      ),
    );
  }
}

// SUMMARY
// Settings page for how this till looks and connects: the brand colour, night mode, calm motion,
// larger text, and a switch that makes the till work without the internet on purpose.
