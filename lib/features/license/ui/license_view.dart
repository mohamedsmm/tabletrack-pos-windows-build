import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/arabic_date.dart';
import '../../../core/license/license.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../data/license_repository.dart';

class LicenseView extends StatelessWidget {
  const LicenseView({
    super.key,
    required this.verified,
    required this.restaurantName,
    required this.onRefresh,
    this.machines = 1,
    this.loading = false,
  });

  final VerifiedLicense? verified;
  final String restaurantName;
  final int machines;
  final VoidCallback onRefresh;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final snapshot = verified?.snapshot;
    final payload = verified?.payload;
    final expires = payload?.expiresOn ?? snapshot?.expiresAt;
    final graceDays = payload?.graceDays ?? snapshot?.graceDays ?? 0;
    final daysLeft = payload?.daysLeft(DateTime.now()) ?? 0;

    return Scaffold(
      backgroundColor: p.bg,
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            SizedBox(width: 430, child: _renewalPanel(p)),
            const SizedBox(width: 12),
            Expanded(child: _statusPanel(p, expires, graceDays, daysLeft, snapshot)),
          ],
        ),
      ),
    );
  }

  Widget _renewalPanel(Palette p) {
    return Panel(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('تجديد الاشتراك', style: T.h1.copyWith(color: p.t1)),
          const SizedBox(height: 2),
          Text('الباقة الحالية: الاحترافية · $machines أجهزة',
              style: T.small.copyWith(color: p.t4)),
          const SizedBox(height: 16),
          for (final plan in const [
            ('شهر واحد', '1,200', 'يتجدد يوم 8 يناير 2027', true),
            ('سنة كاملة', '12,000', 'حتى 8 ديسمبر 2027 · وفر شهرين', false),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: plan.$4 ? Palette.accent.withValues(alpha: 0.07) : p.card,
                  borderRadius: BorderRadius.circular(R.tile),
                  border: Border.all(
                    color: plan.$4 ? Palette.accent : p.w06,
                    width: plan.$4 ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(plan.$1, style: T.label.copyWith(color: p.t1)),
                          Text(plan.$3, style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                        ],
                      ),
                    ),
                    MoneyText(Money.parse(plan.$2),
                        style: T.moneyBig.copyWith(fontSize: 20), symbol: true),
                    const SizedBox(width: 10),
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: plan.$4 ? Palette.accent : p.w14,
                          width: plan.$4 ? 5 : 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 6),
          CardBox(
            child: Text(
              'افتح صفحة الباقات من لوحة التحكم، وادفع بالبطاقة أو حوّل على إنستاباي ثم اضغط «التحقق من التجديد».',
              style: T.small.copyWith(color: p.t4, height: 1.7, fontSize: 12.5),
            ),
          ),
          const SizedBox(height: 14),
          PrimaryButton(
            label: loading ? 'جارٍ التحقق…' : 'التحقق من التجديد',
            height: 54,
            expand: true,
            onTap: onRefresh,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: Divider(color: p.w08)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text('أو بدون إنترنت',
                    style: T.tiny.copyWith(color: p.t5, fontSize: 11)),
              ),
              Expanded(child: Divider(color: p.w08)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'يرسل لك الدعم ملف التجديد على واتساب، احفظه على الجهاز ثم افتحه من هنا، أو انسخ نصه والصقه.',
            style: T.small.copyWith(color: p.t4, height: 1.7, fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: GhostButton(label: 'فتح ملف التجديد', height: 50, onTap: () {})),
              const SizedBox(width: 8),
              Expanded(child: GhostButton(label: 'لصق نص التجديد', height: 50, onTap: () {})),
            ],
          ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _statusPanel(
    Palette p,
    DateTime? expires,
    int graceDays,
    int daysLeft,
    LicenseSnapshot? snapshot,
  ) {
    final state = snapshot?.state ?? 'unknown';
    final ratio = graceDays == 0 ? 0.0 : (daysLeft / graceDays).clamp(0.0, 1.0);
    return Panel(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Spacer(),
              StatusPill(
                label: snapshot?.stateLabel ?? 'غير معروف',
                tone: state == 'active'
                    ? PillTone.good
                    : state == 'locked'
                        ? PillTone.bad
                        : PillTone.warn,
                dot: true,
              ),
              const SizedBox(width: 8),
              StatusPill(label: 'فترة سماح $graceDays يوم', tone: PillTone.neutral),
            ],
          ),
          const Spacer(),
          Center(
            child: Column(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: Palette.accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: const Icon(Icons.receipt_long_outlined,
                      size: 36, color: Palette.accent),
                ),
                const SizedBox(height: 18),
                Text(
                  expires == null
                      ? 'تعذّر قراءة الترخيص'
                      : 'ينتهي الاشتراك يوم ${expires.day} ${ArabicDate.month(expires)}',
                  style: T.h1.copyWith(color: p.t1, fontSize: 28),
                ),
                const SizedBox(height: 6),
                Text(
                  'أعطينا فترة سماح ليستمر العمل. بعد انتهائها سيتوقف البيع على كل أجهزة الفرع حتى التجديد.',
                  textAlign: TextAlign.center,
                  style: T.small.copyWith(color: p.t4, height: 1.8),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: 520,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Text('متبقي من فترة السماح',
                              style: T.small.copyWith(color: p.t4)),
                          const Spacer(),
                          Text('$daysLeft من $graceDays أيام',
                              style: T.small.copyWith(color: p.t1)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 10,
                          backgroundColor: p.w08,
                          valueColor: AlwaysStoppedAnimation(
                            ratio < 0.3 ? p.bad : p.t1,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      for (final line in const [
                        'تسجيل طلبات جديدة واستلام الدفع',
                        'عرض الطلبات السابقة وطباعتها',
                        'إغلاق الوردية وجرد الدرج',
                        'رفع البيانات المعلّقة للسيرفر',
                      ])
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle, size: 16, color: p.good),
                              const SizedBox(width: 8),
                              Text(line, style: T.small.copyWith(color: p.t3)),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                GhostButton(
                  label: 'متابعة العمل (متبقي $daysLeft أيام)',
                  height: 48,
                  onTap: () {},
                ),
              ],
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class VerifiedLicense {
  const VerifiedLicense({required this.snapshot, this.payload, this.verdict});

  final LicenseSnapshot snapshot;
  final LicensePayload? payload;
  final LicenseVerdict? verdict;

  bool get signatureValid => payload != null;
}
