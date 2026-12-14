import 'package:flutter/material.dart';
import '../../../core/arabic_date.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../domain/license_models.dart';
import '../domain/package_models.dart';

class LicenseView extends StatelessWidget {
  const LicenseView({
    super.key,
    required this.verified,
    required this.restaurantName,
    required this.onRefresh,
    this.onPayByCard,
    this.planName,
    this.offers = const [],
    this.loading = false,
  });

  final VerifiedLicense? verified;
  final String restaurantName;
  final String? planName;
  final List<PlanOffer> offers;
  final VoidCallback onRefresh;
  final VoidCallback? onPayByCard;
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

  String _planLine() {
    final snapshot = verified?.snapshot;
    final limit = snapshot?.machinesLimit;
    final used = snapshot?.machinesUsed;
    final devices = limit == null
        ? 'أجهزة غير محدودة'
        : used == null
            ? 'حتى $limit أجهزة'
            : '$used من $limit أجهزة';
    final plan = planName ?? snapshot?.packageName;
    return plan == null || plan.isEmpty ? devices : 'الباقة الحالية: $plan · $devices';
  }

  Widget _renewalPanel(Palette p) {
    return Panel(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('تجديد الاشتراك', style: T.h1.copyWith(color: p.t1)),
          const SizedBox(height: 2),
          Text(_planLine(), style: T.small.copyWith(color: p.t4)),
          const SizedBox(height: 16),
          for (final plan in offers)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: plan.recommended ? Palette.accent.withValues(alpha: 0.07) : p.card,
                  borderRadius: BorderRadius.circular(R.tile),
                  border: Border.all(
                    color: plan.recommended ? Palette.accent : p.w06,
                    width: plan.recommended ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(plan.name, style: T.label.copyWith(color: p.t1)),
                          if (plan.note.isNotEmpty)
                            Text(plan.note, style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                        ],
                      ),
                    ),
                    Text(plan.priceLine, style: T.label.copyWith(color: p.t1)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 6),
          if (onPayByCard != null && verified?.snapshot.cardPayment == true) ...[
            PrimaryButton(
              label: 'الدفع بالبطاقة',
              icon: Icons.credit_card_rounded,
              height: 54,
              expand: true,
              onTap: onPayByCard,
            ),
            const SizedBox(height: 10),
          ],
          CardBox(
            child: Text(
              'إذا دفعت من لوحة التحكم أو حوّلت على إنستاباي، اضغط «التحقق من التجديد».',
              style: T.small.copyWith(color: p.t4, height: 1.7, fontSize: 12.5),
            ),
          ),
          const SizedBox(height: 14),
          SoftButton(
            label: loading ? 'جارٍ التحقق…' : 'التحقق من التجديد',
            height: 48,
            expand: true,
            onTap: onRefresh,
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
                  child: Icon(Icons.receipt_long_outlined,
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
              ],
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
