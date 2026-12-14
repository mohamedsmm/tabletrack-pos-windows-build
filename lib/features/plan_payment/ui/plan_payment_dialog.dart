import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../controllers/plan_payment_controller.dart';
import '../domain/plan_payment_models.dart';
import 'bank_check_view.dart';
import 'card_formatters.dart';

/// Returns true when a plan was paid.
Future<bool> showPlanPaymentDialog(BuildContext context) async =>
    await showDialog<bool>(context: context, barrierDismissible: false, builder: (_) => const PlanPaymentDialog()) ?? false;

class PlanPaymentDialog extends ConsumerStatefulWidget {
  const PlanPaymentDialog({super.key});

  @override
  ConsumerState<PlanPaymentDialog> createState() => _PlanPaymentDialogState();
}

class _PlanPaymentDialogState extends ConsumerState<PlanPaymentDialog> {
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();
  final _holder = TextEditingController();

  @override
  void dispose() {
    for (final field in [_number, _expiry, _cvv, _holder]) {
      field.dispose();
    }
    super.dispose();
  }

  void _pay() {
    ref.read(planPaymentProvider.notifier).pay(
          number: _number.text,
          expiry: _expiry.text,
          cvv: _cvv.text,
          holder: _holder.text,
          language: 'ar',
        );
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final state = ref.watch(planPaymentProvider);
    // The security code is never kept once an attempt is over.
    ref.listen(planPaymentProvider.select((state) => state.stage), (_, stage) {
      if (stage == PayStage.done || stage == PayStage.failed) _cvv.clear();
    });
    final busy = state.stage == PayStage.checking || state.stage == PayStage.charging;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: PopIn(
        child: Dialog(
          backgroundColor: p.card,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(R.card)),
          child: SizedBox(
            width: state.stage == PayStage.bank ? 560 : 460,
            height: state.stage == PayStage.bank ? 640 : null,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lock_outline_rounded, size: 20, color: p.good),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_title(state.stage), style: T.h2.copyWith(color: p.t1))),
                      if (!busy)
                        GhostButton(
                          label: state.stage == PayStage.done ? 'تم' : 'إغلاق',
                          height: 36,
                          onTap: () => Navigator.of(context).pop(state.stage == PayStage.done),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (state.stage == PayStage.bank)
                    Expanded(
                      child: BankCheckView(
                        html: state.challenge!.html,
                        onReturned: ref.read(planPaymentProvider.notifier).bankReturned,
                      ),
                    )
                  else
                    Flexible(child: SingleChildScrollView(child: _body(p, state, busy))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _title(PayStage stage) => switch (stage) {
        PayStage.bank => 'تأكيد البنك',
        PayStage.done => 'تم الدفع',
        PayStage.failed => 'لم يكتمل الدفع',
        _ => 'تجديد الاشتراك بالبطاقة',
      };

  Widget _body(Palette p, PlanPaymentState state, bool busy) {
    if (state.stage == PayStage.done) {
      return _Outcome(icon: Icons.check_circle_rounded, color: p.good, text: 'تم تفعيل الباقة «${state.plan?.name ?? ''}». شكرًا لك.');
    }
    if (state.stage == PayStage.failed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Outcome(icon: Icons.error_outline_rounded, color: p.bad, text: state.error ?? 'لم يكتمل الدفع.'),
          const SizedBox(height: 16),
          PrimaryButton(label: 'المحاولة مرة أخرى', height: 48, expand: true, onTap: ref.read(planPaymentProvider.notifier).startOver),
        ],
      );
    }
    if (state.plans == null) {
      return Padding(padding: const EdgeInsets.all(30), child: Center(child: CircularProgressIndicator(color: Palette.accent)));
    }
    if (state.plans!.isEmpty) {
      return Text(state.error ?? 'لا توجد باقات متاحة للدفع بالبطاقة.', style: T.body.copyWith(color: p.t4));
    }

    final plan = state.plan;
    final controller = ref.read(planPaymentProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final option in state.plans!)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _PlanTile(plan: option, selected: option.id == state.planId, annual: state.annual, onTap: busy ? null : () => controller.select(option.id)),
          ),
        if (plan != null && !plan.isLifetime && plan.monthly != null && plan.annual != null) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(child: _PeriodButton(label: 'شهري', selected: !state.annual, onTap: busy ? null : () => controller.setAnnual(false))),
              const SizedBox(width: 8),
              Expanded(child: _PeriodButton(label: 'سنوي', selected: state.annual, onTap: busy ? null : () => controller.setAnnual(true))),
            ],
          ),
        ],
        const SizedBox(height: 16),
        PosField(label: 'رقم البطاقة', controller: _number, hint: '0000 0000 0000 0000', latin: true, enabled: !busy, inputFormatters: const [CardNumberFormatter()]),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: PosField(label: 'تاريخ الانتهاء', controller: _expiry, hint: 'MM/YY', latin: true, enabled: !busy, inputFormatters: const [CardExpiryFormatter()])),
            const SizedBox(width: 12),
            Expanded(child: PosField(label: 'رمز الأمان CVV', controller: _cvv, hint: '•••', obscure: true, latin: true, enabled: !busy, inputFormatters: const [DigitsOnly()])),
          ],
        ),
        const SizedBox(height: 12),
        PosField(label: 'الاسم على البطاقة', controller: _holder, latin: true, enabled: !busy),
        if (state.error != null) ...[
          const SizedBox(height: 10),
          Text(state.error!, style: T.small.copyWith(color: p.bad)),
        ],
        const SizedBox(height: 16),
        PrimaryButton(
          label: switch (state.stage) {
            PayStage.checking => 'جارٍ التحقق من البطاقة…',
            PayStage.charging => 'جارٍ إتمام الدفع…',
            _ => state.amount == null ? 'ادفع' : 'ادفع ${_money(state.amount!)} ج.م',
          },
          height: 52,
          expand: true,
          onTap: busy ? null : _pay,
        ),
        const SizedBox(height: 8),
        Text(
          'بيانات البطاقة تُرسل مباشرة إلى البنك ولا تُحفظ على هذا الجهاز ولا على خوادمنا.',
          textAlign: TextAlign.center,
          style: T.tiny.copyWith(color: p.t4, fontSize: 11),
        ),
      ],
    );
  }
}

String _money(double value) => value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toStringAsFixed(2);

class _PlanTile extends StatelessWidget {
  const _PlanTile({required this.plan, required this.selected, required this.annual, required this.onTap});

  final PayablePlan plan;
  final bool selected;
  final bool annual;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final price = plan.priceFor(annual: annual) ?? plan.monthly ?? plan.annual;
    final period = plan.isLifetime ? 'مرة واحدة' : (annual && plan.annual != null ? 'سنويًا' : 'شهريًا');
    return Tappable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Motion.of(160),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected ? Palette.accent.withValues(alpha: 0.08) : p.w03,
          borderRadius: BorderRadius.circular(R.tile),
          border: Border.all(color: selected ? Palette.accent : p.w06, width: selected ? 1.5 : 1),
        ),
        child: Row(
          children: [
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off, size: 20, color: selected ? Palette.accent : p.t4),
            const SizedBox(width: 10),
            Expanded(
              child: Text(plan.isCurrent ? '${plan.name} · باقتك الحالية' : plan.name, style: T.label.copyWith(color: p.t1)),
            ),
            if (price != null) Text('${_money(price)} ج.م $period', style: T.label.copyWith(color: p.t1)),
          ],
        ),
      ),
    );
  }
}

class _PeriodButton extends StatelessWidget {
  const _PeriodButton({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => selected
      ? PrimaryButton(label: label, height: 40, expand: true, onTap: onTap)
      : SoftButton(label: label, height: 40, expand: true, onTap: onTap);
}

class _Outcome extends StatelessWidget {
  const _Outcome({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Column(
          children: [
            Icon(icon, size: 56, color: color),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center, style: T.body.copyWith(color: Palette.of(context).t1, height: 1.7)),
          ],
        ),
      );
}

// SUMMARY
// The plan payment window: lists the plans with their price, monthly or yearly, takes the card on the
// app's own form, shows the bank's code page inside the window, and ends on a clear paid or not-paid
// message with a way to try again.
