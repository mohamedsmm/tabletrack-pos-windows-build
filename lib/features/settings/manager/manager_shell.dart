import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import 'manager_sections.dart';

/// The manager settings frame: a grouped tree on the start side and one canvas
/// that every section draws into. It owns nothing but the choice of section,
/// so the same frame carries the overview, a form and a hosted screen alike.
class ManagerSettingsView extends StatefulWidget {
  const ManagerSettingsView({
    super.key,
    required this.selected,
    required this.onSelect,
    required this.title,
    required this.subtitle,
    required this.body,
    this.actions = const [],
    this.badges = const {},
    this.allowed,
    this.footer,
    this.framed = true,
  });

  final String selected;
  final ValueChanged<String> onSelect;
  final String title;
  final String subtitle;
  final Widget body;
  final List<Widget> actions;

  /// A short count or state shown on the right of a tree row, e.g. the number
  /// of taxes or a device that is offline.
  final Map<String, ({String label, PillTone tone})> badges;

  /// Section ids this user may open. Null means every section.
  final Set<String>? allowed;

  final Widget? footer;

  /// False for a section that is an existing screen with its own panel and
  /// title: the hub then gives it the canvas instead of a second frame.
  final bool framed;

  @override
  State<ManagerSettingsView> createState() => _ManagerSettingsViewState();
}

class _ManagerSettingsViewState extends State<ManagerSettingsView> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool _visible(ManagerSection section) {
    if (widget.allowed != null && !widget.allowed!.contains(section.id)) return false;
    if (_query.isEmpty) return true;
    final needle = _query.trim();
    return section.title.contains(needle) || section.subtitle.contains(needle);
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return LayoutBuilder(
      builder: (context, constraints) => _build(context, p, constraints.maxWidth),
    );
  }

  Widget _build(BuildContext context, Palette p, double maxWidth) {
    final navWidth = maxWidth < 1100 ? 248.0 : 286.0;
    return Row(
      children: [
        SizedBox(
          width: navWidth,
          child: Panel(
            padding: const EdgeInsets.fromLTRB(10, 16, 10, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('الإعدادات', style: T.h3.copyWith(color: p.t1)),
                      Text('كل ما يخص المطعم في مكان واحد',
                          style: T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: SearchBox(
                    hint: 'ابحث في الإعدادات',
                    controller: _search,
                    height: 38,
                    onChanged: (value) => setState(() => _query = value),
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Stack(
                    children: [
                      Scrollbar(
                        controller: _scroll,
                        thumbVisibility: true,
                        thickness: 3,
                        radius: const Radius.circular(3),
                        child: ListView(
                    controller: _scroll,
                    padding: const EdgeInsets.only(bottom: 22, left: 2),
                    children: [
                      for (final group in managerGroups)
                        if (group.sections.any(_visible)) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                            child: Text(
                              group.title,
                              style: T.tiny.copyWith(
                                color: p.t5,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          for (final section in group.sections)
                            if (_visible(section))
                              _TreeRow(
                                section: section,
                                active: section.id == widget.selected,
                                badge: widget.badges[section.id],
                                onTap: () => widget.onSelect(section.id),
                              ),
                        ],
                    ],
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: IgnorePointer(
                          child: Container(
                            height: 22,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [p.panel.withValues(alpha: 0), p.panel],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.footer != null) ...[
                  const SizedBox(height: 8),
                  widget.footer!,
                ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: widget.framed
              ? Panel(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
            child: Align(
              alignment: AlignmentDirectional.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 820),
                child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(widget.title, style: T.h2.copyWith(color: p.t1)),
                          const SizedBox(height: 3),
                          Text(widget.subtitle, style: T.small.copyWith(color: p.t4)),
                        ],
                      ),
                    ),
                    if (widget.actions.isNotEmpty) ...[
                      const SizedBox(width: 12),
                      Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: widget.actions),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                Expanded(child: widget.body),
              ],
                ),
              ),
            ),
          )
              : widget.body,
        ),
      ],
    );
  }
}

class _TreeRow extends StatelessWidget {
  const _TreeRow({
    required this.section,
    required this.active,
    required this.onTap,
    this.badge,
  });

  final ManagerSection section;
  final bool active;
  final VoidCallback onTap;
  final ({String label, PillTone tone})? badge;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Tooltip(
        message: '${section.title} · ${section.subtitle}',
        waitDuration: const Duration(milliseconds: 600),
        child: Tappable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: active ? Palette.accent.withValues(alpha: 0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(R.tile),
          ),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: active ? Palette.accent : p.w05,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  section.icon,
                  size: 17,
                  color: active ? const Color(0xFF0A0A0B) : p.t4,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  section.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: T.label.copyWith(
                    fontSize: 13,
                    color: active ? p.t1 : p.t2,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: 6),
                StatusPill(label: badge!.label, tone: badge!.tone, height: 21, fontSize: 10),
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }
}
