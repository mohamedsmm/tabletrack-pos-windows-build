import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import 'manager_sections.dart';

/// Everything the overview states about the restaurant. Built from the
/// repositories the app already reads, so the page never invents a number.
class ManagerOverviewData {
  const ManagerOverviewData({
    required this.restaurantName,
    required this.branchName,
    required this.packageName,
    this.trialDays,
    this.trialEndsLabel,
    required this.openNow,
    required this.openLabel,
    required this.devicesUsed,
    required this.devicesLimit,
    required this.staffCount,
    required this.taxCount,
    required this.paymentCount,
    required this.printerCount,
    required this.printersOffline,
    required this.online,
    required this.lastSyncLabel,
    required this.pendingUploads,
    required this.roles,
    required this.capabilities,
    required this.alerts,
  });

  final String restaurantName;
  final String branchName;
  final String packageName;
  final int? trialDays;
  final String? trialEndsLabel;
  final bool openNow;
  final String openLabel;
  final int devicesUsed;
  final int devicesLimit;
  final int staffCount;
  final int taxCount;
  final int paymentCount;
  final int printerCount;
  final int printersOffline;
  final bool online;
  final String lastSyncLabel;
  final int pendingUploads;
  final List<String> roles;
  final List<String> capabilities;
  final List<ManagerAlert> alerts;

  /// The detail line a section card shows, from the counts above.
  String detailFor(String sectionId) => switch (sectionId) {
        'menu' => 'الأقسام والأصناف والأسعار',
        'taxes' => taxCount == 0 ? 'لا توجد ضرائب بعد' : '$taxCount ضرائب مطبّقة',
        'orderTypes' => 'الأنواع المتاحة على شاشة البيع',
        'kitchens' => 'المحطات وطابعاتها',
        'delivery' => 'الرسوم وشرائح المسافة',
        'receipt' => 'ما يظهر على الفاتورة',
        'payments' => paymentCount == 0 ? 'لا توجد طرق دفع' : '$paymentCount طرق دفع',
        'printers' => printerCount == 0
            ? 'لا توجد طابعات'
            : printersOffline == 0
                ? '$printerCount طابعات متصلة'
                : '$printerCount طابعات · $printersOffline غير متصلة',
        'staff' => staffCount == 0 ? 'لا يوجد موظفون' : '$staffCount موظفين',
        'devices' => '$devicesUsed من $devicesLimit أجهزة',
        'license' => packageName,
        'restaurant' => '$branchName · ${roles.isEmpty ? 'مستخدم' : roles.first}',
        'appearance' => 'اللون والوضع والعمل بدون إنترنت',
        'sync' => online ? 'متصل · $lastSyncLabel' : 'بدون اتصال',
        'backup' => 'نسخة قاعدة البيانات المحلية',
        'about' => 'الإصدار والجهاز والسيرفر',
        _ => '',
      };

  /// The badge a section card shows, or null when there is nothing to say.
  ({String label, PillTone tone})? badgeFor(String sectionId) => switch (sectionId) {
        'taxes' when taxCount > 0 => (label: '$taxCount', tone: PillTone.neutral),
        'payments' when paymentCount > 0 => (label: '$paymentCount', tone: PillTone.neutral),
        'printers' when printersOffline > 0 => (label: '$printersOffline غير متصل', tone: PillTone.warn),
        'printers' when printerCount > 0 => (label: 'متصلة', tone: PillTone.good),
        'staff' when staffCount > 0 => (label: '$staffCount', tone: PillTone.neutral),
        'devices' => (label: '$devicesUsed/$devicesLimit', tone: PillTone.neutral),
        'license' when trialDays != null => (label: 'تجربة', tone: PillTone.warn),
        'sync' when !online => (label: 'بدون اتصال', tone: PillTone.bad),
        'sync' when pendingUploads > 0 => (label: '$pendingUploads بانتظار الرفع', tone: PillTone.warn),
        _ => null,
      };
}

class ManagerAlert {
  const ManagerAlert({required this.text, required this.tone, this.sectionId});

  final String text;
  final PillTone tone;
  final String? sectionId;
}

class ManagerOverviewView extends StatelessWidget {
  const ManagerOverviewView({super.key, required this.data, required this.onOpen, this.allowed});

  final ManagerOverviewData data;
  final ValueChanged<String> onOpen;
  // Null shows every section; the till passes the ones this staff member may open.
  final Set<String>? allowed;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final cards = [
      for (final group in managerGroups)
        for (final section in group.sections)
          if (section.id != 'overview' && (allowed?.contains(section.id) ?? true)) section,
    ];
    final main = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 10.0;
            final columns = constraints.maxWidth >= 560 ? 2 : 1;
            final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
            final tiles = <Widget>[
              _StateTile(
                label: 'التجربة',
                value: data.trialDays == null ? '—' : '${data.trialDays}',
                suffix: 'أيام',
                note: data.trialEndsLabel ?? 'حسب الباقة',
                tone: PillTone.warn,
                pill: data.trialDays == null ? null : 'متبقي',
              ),
              _StateTile(
                label: 'حالة الفرع',
                value: data.openNow ? 'مفتوح' : 'مغلق',
                suffix: 'الآن',
                note: data.openLabel,
                tone: data.openNow ? PillTone.good : PillTone.neutral,
                pill: data.openNow ? 'نشط' : 'مغلق',
              ),
              _StateTile(
                label: 'أجهزة الكاشير',
                value: '${data.devicesUsed}',
                suffix: 'من ${data.devicesLimit}',
                note: 'حسب الباقة',
                tone: PillTone.neutral,
                pill: data.devicesUsed >= data.devicesLimit ? 'الحد الأقصى' : 'متاح',
              ),
              _StateTile(
                label: 'المزامنة',
                value: data.online ? 'متصل' : 'بدون',
                suffix: data.online ? null : 'اتصال',
                note: data.lastSyncLabel,
                tone: data.online ? PillTone.good : PillTone.bad,
                pill: data.pendingUploads == 0 ? 'مكتملة' : '${data.pendingUploads} معلّقة',
                dot: true,
              ),
            ];
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final tile in tiles) SizedBox(width: width, height: 104, child: tile),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        Text('أقسام الإعدادات', style: T.h3.copyWith(color: p.t1)),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 10.0;
            final columns = constraints.maxWidth >= 620 ? 2 : 1;
            final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final section in cards)
                  SizedBox(
                    width: width,
                    child: _SectionCard(
                      section: section,
                      detail: data.detailFor(section.id),
                      badge: data.badgeFor(section.id),
                      onTap: () => onOpen(section.id),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
    final side = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (data.alerts.isNotEmpty) ...[
          CardBox(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('يحتاج انتباهك', style: T.label.copyWith(color: p.t1)),
                const SizedBox(height: 8),
                for (final alert in data.alerts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Tappable(
                      onTap: alert.sectionId == null ? null : () => onOpen(alert.sectionId!),
                      child: Row(
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            margin: const EdgeInsets.only(left: 8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: switch (alert.tone) {
                                PillTone.bad => p.bad,
                                PillTone.warn => const Color(0xFFB45309),
                                PillTone.good => p.good,
                                _ => p.t4,
                              },
                            ),
                          ),
                          Expanded(
                            child: Text(alert.text, style: T.small.copyWith(color: p.t2)),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
        CardBox(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('من يقدر يغيّر', style: T.label.copyWith(color: p.t1)),
              const SizedBox(height: 10),
              if (data.roles.isEmpty)
                Text('دور غير محدد', style: T.small.copyWith(color: p.t4))
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final role in data.roles) StatusPill(label: role, tone: PillTone.accent),
                  ],
                ),
              const SizedBox(height: 10),
              for (final capability in data.capabilities)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Icon(Icons.check, size: 15, color: p.good),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(capability,
                            style: T.small.copyWith(color: p.t3, fontSize: 12.5)),
                      ),
                    ],
                  ),
                ),
              if (data.capabilities.isEmpty)
                Text('هذا المستخدم لا يغيّر إعدادات المطعم.',
                    style: T.small.copyWith(color: p.t4, fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        CardBox(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('المطعم', style: T.label.copyWith(color: p.t1)),
              const SizedBox(height: 8),
              Text(data.restaurantName, style: T.body.copyWith(color: p.t1)),
              const SizedBox(height: 2),
              Text(data.branchName, style: T.small.copyWith(color: p.t4)),
              const SizedBox(height: 6),
              StatusPill(label: data.packageName, tone: PillTone.info),
            ],
          ),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 760) {
          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [main, const SizedBox(height: 12), side],
            ),
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: SingleChildScrollView(child: main)),
            const SizedBox(width: 12),
            SizedBox(width: 320, child: SingleChildScrollView(child: side)),
          ],
        );
      },
    );
  }
}

class _StateTile extends StatelessWidget {
  const _StateTile({
    required this.label,
    required this.value,
    required this.note,
    required this.tone,
    this.suffix,
    this.pill,
    this.dot = false,
  });

  final String label;
  final String value;
  final String? suffix;
  final String note;
  final PillTone tone;
  final String? pill;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return CardBox(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: T.tiny.copyWith(color: p.t4)),
              ),
              if (pill != null) ...[
                const SizedBox(width: 4),
                StatusPill(label: pill!, tone: tone, height: 20, fontSize: 9.5, dot: dot),
              ],
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Num(value, style: T.h1.copyWith(fontSize: 22, color: p.t1)),
                if (suffix != null && suffix!.isNotEmpty) ...[
                  const SizedBox(width: 5),
                  Text(suffix!, maxLines: 1,
                      style: T.tiny.copyWith(color: p.t4)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(note, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: T.tiny.copyWith(color: p.t5, fontSize: 10.5)),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.section,
    required this.detail,
    required this.onTap,
    this.badge,
  });

  final ManagerSection section;
  final String detail;
  final ({String label, PillTone tone})? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return CardBox(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.w05,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(section.icon, size: 19, color: p.t3),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(section.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: T.label.copyWith(color: p.t1, fontSize: 13.5)),
                const SizedBox(height: 1),
                Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
              ],
            ),
          ),
          if (badge != null) ...[
            const SizedBox(width: 6),
            StatusPill(label: badge!.label, tone: badge!.tone, height: 22, fontSize: 10.5),
          ],
          const SizedBox(width: 4),
          Icon(Icons.chevron_left, size: 18, color: p.t5),
        ],
      ),
    );
  }
}
