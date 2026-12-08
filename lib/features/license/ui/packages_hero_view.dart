import 'package:flutter/material.dart';

import '../../../core/arabic_date.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../domain/package_models.dart';
import 'module_catalog.dart';

/// Layout A, the one Mo picked: the current plan as a compact strip at the top,
/// then every package the server ships as a card, read straight from
/// `GET /pos/packages`. Nothing on this screen is a name or a price the app
/// made up: an empty field is simply not drawn.
class PackagesHeroView extends StatelessWidget {
  const PackagesHeroView({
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
    // The current plan first so it is on screen without scrolling, then the
    // recommended one, then the server's own order for the rest.
    final ordered = <PosPackage>[
      ...model.packages.where(model.isCurrentPlan),
      ...model.packages.where(
        (pkg) => pkg.isRecommended && !model.isCurrentPlan(pkg),
      ),
      ...model.packages.where(
        (pkg) => !pkg.isRecommended && !model.isCurrentPlan(pkg),
      ),
    ];
    final rows = <List<PosPackage>>[];
    for (var i = 0; i < ordered.length; i += 2) {
      rows.add(
        ordered.sublist(i, i + 2 > ordered.length ? ordered.length : i + 2),
      );
    }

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
                  Text(
                    'باقتك الحالية، وكل باقة متاحة على حسابك.',
                    style: T.small.copyWith(color: p.t4),
                  ),
                ],
              ),
            ),
            if (onDismiss != null)
              GhostButton(label: 'إغلاق', onTap: onDismiss, height: 36),
          ],
        ),
        const SizedBox(height: 12),
        _currentStrip(context, p),
        const SizedBox(height: 18),
        Row(
          children: [
            const Expanded(child: SectionLabel('الباقات')),
            Text(
              '${model.packages.length} باقة',
              style: T.tiny.copyWith(color: p.t4),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                for (final row in rows)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < row.length; i++) ...[
                            if (i > 0) const SizedBox(width: 16),
                            Expanded(child: _packageCard(context, p, row[i])),
                          ],
                          if (row.length == 1) ...[
                            const SizedBox(width: 16),
                            const Expanded(child: SizedBox()),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// The current plan, compact: who it is, its state, and the three facts the
  /// merchant actually asks about.
  Widget _currentStrip(BuildContext context, Palette p) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 13, 18, 13),
      decoration: BoxDecoration(
        color: Palette.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(R.panel),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Palette.accent,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.diamond_outlined,
              size: 20,
              color: Color(0xFF0A0A0B),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('الباقة الحالية', style: T.tiny.copyWith(color: p.t4)),
              const SizedBox(height: 2),
              Row(
                children: [
                  Text(
                    model.hasPlan ? model.planName : 'لا توجد باقة',
                    style: T.h2.copyWith(color: p.t1, fontSize: 20),
                  ),
                  const SizedBox(width: 8),
                  if (model.hasPlan)
                    StatusPill(
                      label: model.stateLabel,
                      tone: model.posEnabled ? PillTone.good : PillTone.warn,
                      dot: true,
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Row(
              children: [
                _fact(
                  p,
                  'ينتهي في',
                  model.expiresAt == null
                      ? '—'
                      : ArabicDate.fullDate(model.expiresAt!),
                  alert: model.isExpiringSoon,
                ),
                _fact(
                  p,
                  'فترة السماح',
                  model.graceDays == 0 ? 'لا توجد' : '${model.graceDays} يوم',
                ),
                _fact(
                  p,
                  'البيع',
                  model.posEnabled ? 'مفتوح' : 'موقوف',
                  alert: !model.posEnabled,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fact(Palette p, String label, String value, {bool alert = false}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: T.tiny.copyWith(color: p.t4)),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: T.small.copyWith(
              color: alert ? p.bad : p.t1,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _packageCard(BuildContext context, Palette p, PosPackage package) {
    final current = model.isCurrentPlan(package);
    final highlighted = current || package.isRecommended;
    final capped = package.cappedLimits;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: BoxDecoration(
        color: highlighted ? Palette.accent.withValues(alpha: 0.07) : p.card,
        borderRadius: BorderRadius.circular(R.card),
        border: highlighted
            ? Border.all(
                color: Palette.accent.withValues(alpha: current ? 0.38 : 0.30),
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  package.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: T.small.copyWith(
                    color: p.t2,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              if (package.isRecommended) ...[
                const SizedBox(width: 8),
                const StatusPill(label: 'مقترحة', tone: PillTone.accent),
              ],
            ],
          ),
          const SizedBox(height: 10),
          if (package.priceLine.isNotEmpty)
            Text(
              package.priceLine,
              style: T.money.copyWith(
                color: p.t1,
                fontSize: 30,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
              ),
            ),
          if (package.priceNote.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(package.priceNote, style: T.tiny.copyWith(color: p.t4)),
          ],
          if (package.description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              package.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: T.tiny.copyWith(color: p.t4, height: 1.5),
            ),
          ],
          const SizedBox(height: 18),
          if (package.modules.isNotEmpty ||
              package.additionalFeatures.isNotEmpty) ...[
            Text('تشمل', style: T.tiny.copyWith(color: p.t4)),
            const SizedBox(height: 8),
            _featureList(p, package),
          ],
          if (capped.isNotEmpty || package.everyLimitUnlimited) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (package.everyLimitUnlimited)
                  _chip(
                    p,
                    'الفروع والأجهزة والأصناف والطلبات والموظفون: بلا حد',
                    plain: true,
                  ),
                for (final fact in capped)
                  _chip(p, '${fact.label}: ${fact.text}', plain: true),
              ],
            ),
          ],
          const Spacer(),
          const SizedBox(height: 18),
          current ? _currentAction(p) : _upgradeAction(package),
        ],
      ),
    );
  }

  /// The current plan says so with the accent, a tick, and a filled row, so the
  /// eye finds it before it reads a single label.
  Widget _currentAction(Palette p) {
    return Container(
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Palette.accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(R.field),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, size: 17, color: Palette.accent),
          const SizedBox(width: 7),
          Text(
            'الباقة الحالية',
            style: T.small.copyWith(
              color: Palette.accent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _upgradeAction(PosPackage package) {
    return PrimaryButton(
      label: 'طلب ترقية',
      height: 44,
      fontSize: 14,
      color: Palette.accent,
      foreground: const Color(0xFF0A0A0B),
      onTap: onUpgrade == null ? null : () => onUpgrade!(package),
    );
  }

  /// Every feature the package carries, in two fixed columns so a long list
  /// breathes instead of running off the card. Fixed row height, icon first,
  /// one line per name.
  Widget _featureList(Palette p, PosPackage package) {
    final items = <String>[
      for (final module in package.modules) module.name,
      ...package.additionalFeatures,
    ];
    final half = (items.length + 1) ~/ 2;
    // A headline module carries one line of explanation. It runs under the two
    // columns so the names keep their grid and the sentence keeps its room.
    final notes = <(String, String)>[
      for (final module in package.modules)
        if (moduleSubtitle(module.name).isNotEmpty)
          (moduleLabel(module.name), moduleSubtitle(module.name)),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _featureColumn(p, items.sublist(0, half)),
            const SizedBox(width: 26),
            _featureColumn(p, items.sublist(half)),
          ],
        ),
        if (notes.isNotEmpty) const SizedBox(height: 10),
        for (final note in notes)
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.cloud_outlined, size: 13, color: p.t4),
                const SizedBox(width: 6),
                Text(
                  '${note.$1}: ',
                  style: T.tiny.copyWith(
                    color: p.t2,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  note.$2,
                  style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _featureColumn(Palette p, List<String> names) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final name in names)
          SizedBox(width: 198, child: _featureRow(p, name)),
      ],
    );
  }

  Widget _featureRow(Palette p, String name) {
    return SizedBox(
      height: 26,
      child: Row(
        children: [
          Icon(moduleIcon(name), size: 15, color: p.t4),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              moduleLabel(name),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: T.tiny.copyWith(color: p.t2, fontSize: 11.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(
    Palette p,
    String label, {
    bool accent = false,
    bool plain = false,
  }) {
    final Color background = accent
        ? Palette.accent.withValues(alpha: 0.12)
        : (plain ? p.bg : p.panel);
    final Color text = accent ? Palette.accent : p.t2;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(R.chip),
      ),
      child: Text(label, style: T.tiny.copyWith(color: text, fontSize: 11)),
    );
  }
}
