import 'package:flutter/material.dart';

import '../../../core/arabic_date.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../domain/package_models.dart';

/// Layout B - split. A summary column on the right, the feature list on the
/// left with its own headers. Kept as the alternative to layout A; it reads the
/// same [PackagesModel], so the two can never disagree.
class PackagesSplitView extends StatelessWidget {
  const PackagesSplitView({
    super.key,
    required this.model,
    this.onUpgrade,
    this.onDismiss,
  });

  final PackagesModel model;
  final void Function(PosPackage package)? onUpgrade;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الباقات والمميزات', style: T.h1.copyWith(color: p.t1)),
                  const SizedBox(height: 2),
                  Text('باقتك الحالية، وما تفتحه كل باقة.',
                      style: T.small.copyWith(color: p.t4)),
                ],
              ),
            ),
            if (onDismiss != null)
              GhostButton(label: 'إغلاق', onTap: onDismiss, height: 36),
          ],
        ),
        const SizedBox(height: 14),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _features(p)),
              const SizedBox(width: 12),
              SizedBox(width: 360, child: _summary(p)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _summary(Palette p) {
    return ListView(
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Palette.accent.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(R.panel),
            border: Border.all(color: Palette.accent.withValues(alpha: 0.30)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Palette.accent,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(Icons.diamond_outlined,
                        size: 23, color: Color(0xFF0A0A0B)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('الباقة الحالية', style: T.tiny.copyWith(color: p.t4)),
                        const SizedBox(height: 2),
                        Text(model.hasPlan ? model.planName : 'لا توجد باقة',
                            style: T.h2.copyWith(color: p.t1)),
                      ],
                    ),
                  ),
                  if (model.hasPlan)
                    StatusPill(
                      label: model.stateLabel,
                      tone: model.posEnabled ? PillTone.good : PillTone.warn,
                      dot: true,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              _fact(p, 'ينتهي في',
                  model.expiresAt == null ? '—' : ArabicDate.fullDate(model.expiresAt!),
                  alert: model.isExpiringSoon),
              const SizedBox(height: 8),
              _fact(p, 'فترة السماح',
                  model.graceDays == 0 ? 'لا توجد' : '${model.graceDays} يوم'),
              const SizedBox(height: 8),
              _fact(p, 'البيع', model.posEnabled ? 'مفتوح' : 'موقوف',
                  alert: !model.posEnabled),
            ],
          ),
        ),
        if (model.packages.where((pkg) => !model.isCurrentPlan(pkg)).isNotEmpty) ...[
          const SizedBox(height: 16),
          const SectionLabel('باقات أخرى'),
          const SizedBox(height: 8),
          CardBox(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final package in model.packages)
                  if (!model.isCurrentPlan(package))
                    _offerRow(p, package),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: p.t1,
            borderRadius: BorderRadius.circular(R.panel),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('ترقية الباقة', style: T.h2.copyWith(color: p.bg, fontSize: 18)),
              const SizedBox(height: 4),
              Text(
                'اختر الباقة، ويُفعّلها فريق الحساب على هذا الجهاز.',
                style: T.tiny.copyWith(color: p.bg.withValues(alpha: 0.7)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _offerRow(Palette p, PosPackage package) {
    return InkWell(
      onTap: onUpgrade == null ? null : () => onUpgrade!(package),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: p.w06)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(package.name,
                      style: T.small
                          .copyWith(color: p.t1, fontWeight: FontWeight.w600)),
                  if (package.priceNote.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(package.priceNote,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: T.tiny.copyWith(color: p.t4)),
                  ],
                ],
              ),
            ),
            if (package.isRecommended) ...[
              const StatusPill(label: 'مقترحة', tone: PillTone.accent),
              const SizedBox(width: 8),
            ],
            if (package.priceLine.isNotEmpty)
              Text(package.priceLine, style: T.money.copyWith(color: p.t1, fontSize: 15)),
          ],
        ),
      ),
    );
  }

  Widget _fact(Palette p, String label, String value, {bool alert = false}) {
    return Row(
      children: [
        Text(label, style: T.small.copyWith(color: p.t4)),
        const Spacer(),
        Text(
          value,
          style: T.small.copyWith(
            color: alert ? p.bad : p.t1,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _features(Palette p) {
    return ListView(
      children: [
        if (model.included.isNotEmpty) ...[
          const SectionLabel('مشمولة في باقتك'),
          const SizedBox(height: 8),
          CardBox(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < model.included.length; i++)
                  _row(p, model.included[i], last: i == model.included.length - 1),
              ],
            ),
          ),
        ],
        if (model.locked.isNotEmpty) ...[
          const SizedBox(height: 16),
          const SectionLabel('يفتحها الترقّي'),
          const SizedBox(height: 8),
          CardBox(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < model.locked.length; i++)
                  _row(p, model.locked[i], last: i == model.locked.length - 1, locked: true),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _row(Palette p, PlanFeature feature, {bool last = false, bool locked = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: p.w06)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: locked ? p.w05 : Palette.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              locked ? Icons.lock_outline : Icons.check_circle_outline,
              size: 16,
              color: locked ? p.t4 : Palette.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(feature.title,
                    style: T.small.copyWith(
                        color: locked ? p.t2 : p.t1, fontWeight: FontWeight.w600)),
                if (feature.description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    locked ? 'تفتحها الترقية' : feature.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: T.tiny.copyWith(color: locked ? Palette.accent : p.t4),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
