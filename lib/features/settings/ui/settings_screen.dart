import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/arabic_date.dart';
import '../../../core/config/app_config.dart';
import '../../../core/feedback/app_sound.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import 'printer_settings_screen.dart';

class SyncCounts {
  const SyncCounts({this.orders = 0, this.audit = 0, this.outbox = 0, this.lastSync});

  final int orders;
  final int audit;
  final int outbox;
  final DateTime? lastSync;

  int get total => orders + audit + outbox;
}

final syncCountsProvider = FutureProvider.autoDispose<SyncCounts>((ref) async {
  final services = ref.read(servicesProvider);
  final sync = services.sync;
  return SyncCounts(
    orders: await sync.pendingOrders(),
    audit: await sync.pendingAudit(),
    outbox: await sync.pendingOutbox(),
    lastSync: sync.lastSyncedAt,
  );
});

class SettingsSection {
  const SettingsSection(this.id, this.title, this.subtitle, this.icon);

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
}

const settingsSections = [
  SettingsSection('sync', 'الجهاز والمزامنة', 'الاتصال والبيانات المحلية', Icons.sync),
  SettingsSection('printer', 'الطابعة', 'عرض الورق والاتصال وطباعة تجريبية', Icons.print_outlined),
  SettingsSection('receipt', 'المطبوعات', 'الإيصالات وتذاكر المطبخ', Icons.description_outlined),
  SettingsSection('receiptSettings', 'الإيصال', 'ما يظهر على الفاتورة', Icons.receipt_long_outlined),
  SettingsSection('taxes', 'الضرائب والرسوم', 'الضريبة والخدمة والتوصيل', Icons.percent),
  SettingsSection('payments', 'طرق الدفع', 'المتاح في شاشة الدفع', Icons.credit_card),
  SettingsSection('general', 'عام', 'اللغة والمظهر والأمان', Icons.tune),
  SettingsSection('devices', 'أجهزة الفرع', 'الأجهزة المتصلة', Icons.devices_other_outlined),
  SettingsSection('staff', 'الموظفين والصلاحيات', 'الأدوار وسجل العمليات', Icons.badge_outlined),
  SettingsSection('einvoice', 'الإيصال الإلكتروني', 'ربط مصلحة الضرائب', Icons.account_balance_outlined),
  SettingsSection('license', 'الاشتراك', 'الترخيص والتجديد', Icons.verified_outlined),
];

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key, this.onOpen});

  final ValueChanged<String>? onOpen;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _selected = 'sync';

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final counts = ref.watch(syncCountsProvider);
    final online = ref.watch(connectivityProvider);
    final p = Palette.of(context);

    return Row(
      children: [
        Expanded(
          child: _selected == 'printer'
              ? const PrinterSettingsPanel()
              : Panel(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('الجهاز والمزامنة', style: T.h1.copyWith(color: p.t1)),
                const SizedBox(height: 2),
                Text(
                  'البرنامج يعمل بالكامل بدون إنترنت، ويرفع كل شيء للسيرفر تلقائيًا عند عودة الاتصال.',
                  style: T.small.copyWith(color: p.t4),
                ),
                const SizedBox(height: 16),
                CardBox(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _Row(label: 'اسم الجهاز', value: session.machineAlias ?? 'جهاز الكاشير'),
                      _Row(label: 'الفرع', value: '${session.restaurantName ?? ''} · ${session.branchName ?? ''}'),
                      _Row(label: 'رقم الجهاز', value: session.machinePublicId ?? '—'),
                      _Row(
                        label: 'تاريخ التفعيل',
                        value: session.activatedAt == null
                            ? '—'
                            : ArabicDate.fullDate(session.activatedAt!),
                        last: true,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: p.w04,
                    borderRadius: BorderRadius.circular(R.tile),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text('التنبيهات', style: T.small.copyWith(color: p.t1)),
                      ),
                      SizedBox(
                        height: 52,
                        child: Row(
                        children: [
                          PosSwitch(
                            value: ref.watch(soundOnlineProvider),
                            onChanged: (value) =>
                                ref.read(soundOnlineProvider.notifier).set(value),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text('صوت عند وصول طلب أونلاين',
                                style: T.small.copyWith(color: p.t2)),
                          ),
                        ],
                        ),
                      ),
                      SizedBox(
                        height: 52,
                        child: Row(
                        children: [
                          PosSwitch(
                            value: ref.watch(soundReadyProvider),
                            onChanged: (value) =>
                                ref.read(soundReadyProvider.notifier).set(value),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text('صوت عند جاهزية طلب في المطبخ',
                                style: T.small.copyWith(color: p.t2)),
                          ),
                        ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: p.w04,
                    borderRadius: BorderRadius.circular(R.field),
                  ),
                  child: Row(
                    children: [
                      PosSwitch(
                        value: ref.watch(posSoundsProvider),
                        onChanged: (value) =>
                            ref.read(posSoundsProvider.notifier).set(value),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('صوت الـPOS', style: T.small.copyWith(color: p.t1)),
                            Text('بيب عند إضافة صنف، ونغمة عند إتمام البيع، وصوت تحذير عند الرفض.',
                                style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const SizedBox(height: 12),
                CardBox(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _Row(
                        label: 'الاتصال',
                        value: online ? 'متصل · ${session.baseUrl ?? ''}' : 'بدون اتصال',
                        trailing: ConnectionDot(online: online),
                      ),
                      _Row(
                        label: 'آخر مزامنة',
                        value: counts.value?.lastSync == null
                            ? 'لم تتم بعد'
                            : ArabicDate.since(counts.value!.lastSync!),
                      ),
                      _Row(label: 'طلبات بانتظار الرفع', value: '${counts.value?.orders ?? 0}'),
                      _Row(label: 'أحداث بانتظار الرفع', value: '${counts.value?.audit ?? 0}'),
                      _Row(
                        label: 'حركات درج بانتظار الرفع',
                        value: '${counts.value?.outbox ?? 0}',
                        last: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    PrimaryButton(
                      label: 'مزامنة الآن',
                      height: 48,
                      onTap: () async {
                        final services = ref.read(servicesProvider);
                        await services.sync.flush();
                        ref.invalidate(syncCountsProvider);
                      },
                    ),
                    const Spacer(),
                    Text('تتم تلقائيًا كل دقيقة عند وجود اتصال',
                        style: T.tiny.copyWith(color: p.t5)),
                  ],
                ),
                const Spacer(),
                Row(
                  children: [
                    PosSwitch(
                      value: session.offlineTestMode,
                      onChanged: (value) => ref
                          .read(sessionProvider.notifier)
                          .update(session.copyWith(offlineTestMode: value)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('تجربة العمل بدون إنترنت',
                              style: T.small.copyWith(color: p.t2)),
                          Text('لمحاكاة سلوك البرنامج عند انقطاع الاتصال.',
                              style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                        ],
                      ),
                    ),
                    PosSwitch(
                      value: session.themeDark,
                      onChanged: (value) =>
                          ref.read(sessionProvider.notifier).setTheme(value),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 340,
          child: Panel(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('الإعدادات', style: T.h1.copyWith(color: p.t1)),
                const SizedBox(height: 10),
                Expanded(
                  child: ListView.separated(
                    itemCount: settingsSections.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final section = settingsSections[index];
                      final active = section.id == _selected;
                      return GestureDetector(
                        onTap: () {
                          if (section.id == 'printer') {
                            setState(() => _selected = 'printer');
                            return;
                          }
                          widget.onOpen?.call(section.id);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: active ? p.w05 : Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: active ? Palette.accent : p.w05,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  section.icon,
                                  size: 18,
                                  color: active ? const Color(0xFF0A0A0B) : p.t3,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(section.title,
                                        style: T.label.copyWith(
                                          color: p.t1,
                                          fontSize: 13.5,
                                          fontWeight: active
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                        )),
                                    Text(section.subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: T.tiny.copyWith(
                                            color: p.t4, fontSize: 10.5)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Text('الإصدار ${AppConfig.appVersion} · بيانات الجهاز محفوظة محليًا',
                    textAlign: TextAlign.center,
                    style: T.tiny.copyWith(color: p.t5, fontSize: 10.5)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.last = false, this.trailing});

  final String label;
  final String value;
  final bool last;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: p.w06)),
      ),
      child: Row(
        children: [
          Text(label, style: T.small.copyWith(color: p.t4)),
          const Spacer(),
          if (trailing != null) ...[trailing!, const SizedBox(width: 8)],
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: T.small.copyWith(color: p.t1, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
