import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/widgets.dart';
import '../../../license/controllers/packages_controller.dart';
import '../../../settings/ui/database_backup_card.dart';

/// ملف المطعم: what this installation belongs to. The restaurant record itself
/// lives on the dashboard, so this page reports it rather than editing it.
class RestaurantSection extends ConsumerWidget {
  const RestaurantSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final session = ref.watch(sessionProvider);
    final plan = ref.watch(packagesProvider).value;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardBox(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  child: Column(
                    children: [
                      _Fact(label: 'المطعم', value: session.restaurantName ?? '—'),
                      _Fact(label: 'الفرع', value: session.branchName ?? '—'),
                      _Fact(label: 'رقم المطعم', value: '${session.restaurantId ?? '—'}'),
                      _Fact(label: 'رقم الفرع', value: '${session.branchId ?? '—'}'),
                      _Fact(label: 'العملة', value: session.currency ?? 'ج.م'),
                      _Fact(label: 'المنطقة الزمنية', value: session.timezone ?? '—'),
                      _Fact(label: 'لغة البرنامج', value: session.language == 'ar' ? 'العربية' : session.language, last: true),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                CardBox(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, size: 18, color: p.t4),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'اسم المطعم والفروع والعملة تُعدّل من لوحة التحكم، والبرنامج يحدّثها عند كل مزامنة.',
                          style: T.small.copyWith(color: p.t4, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 320,
          child: CardBox(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('الباقة', style: T.label.copyWith(color: p.t1)),
                const SizedBox(height: 8),
                Text(plan?.planName ?? 'غير معروفة', style: T.body.copyWith(color: p.t1)),
                const SizedBox(height: 4),
                Text(plan?.stateLabel ?? '', style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final role in session.roles)
                      StatusPill(label: role, tone: PillTone.accent),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// النسخ الاحتياطي: the device database is the only copy of the orders taken
/// offline, so this section exists on its own.
class BackupSection extends ConsumerWidget {
  const BackupSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardBox(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('نسخة قاعدة البيانات', style: T.label.copyWith(color: p.t1)),
                const SizedBox(height: 4),
                Text(
                  'تحفظ نسخة من قاعدة بيانات الجهاز: الطلبات والورديات والمدفوعات المسجّلة محليًا. '
                  'خذ نسخة قبل أي تحديث للبرنامج.',
                  style: T.small.copyWith(color: p.t4, fontSize: 12, height: 1.5),
                ),
                const SizedBox(height: 12),
                const DatabaseBackupCard(),
              ],
            ),
          ),
          const SizedBox(height: 12),
          CardBox(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                Icon(Icons.cloud_outlined, size: 18, color: p.t4),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'النسخة على السيرفر والاستعادة منها تتم من لوحة التحكم، ومنها أيضًا تصدير واستيراد البيانات.',
                    style: T.small.copyWith(color: p.t4, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// عن البرنامج: the facts support asks for first.
class AboutSection extends ConsumerWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final session = ref.watch(sessionProvider);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardBox(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Column(
              children: [
                _Fact(label: 'البرنامج', value: AppConfig.appName),
                _Fact(label: 'الإصدار', value: AppConfig.appVersion),
                _Fact(label: 'السيرفر', value: session.baseUrl ?? AppConfig.defaultBaseUrl),
                _Fact(label: 'رقم الجهاز', value: session.machinePublicId ?? '—'),
                _Fact(label: 'المستخدم', value: session.userName ?? '—'),
                _Fact(label: 'البريد', value: session.userEmail ?? '—', last: true),
              ],
            ),
          ),
          const SizedBox(height: 12),
          CardBox(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                Icon(Icons.shield_outlined, size: 18, color: p.t4),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'الترخيص يُتحقق منه على الجهاز بدون إنترنت. عند وجود نسخة أحدث يعلمك البرنامج قبل التحديث.',
                    style: T.small.copyWith(color: p.t4, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value, this.last = false});

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: p.w06)),
      ),
      child: Row(
        children: [
          Text(label, style: T.small.copyWith(color: p.t4, fontSize: 12.5)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: T.small.copyWith(color: p.t1, fontWeight: FontWeight.w500, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}
