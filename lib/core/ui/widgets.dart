import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../money.dart';
import '../theme/tokens.dart';

/// The design's outer surface: `background: var(--panel); border: 1px solid var(--w06);
/// border-radius: 28px`.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.width,
    this.radius = R.panel,
    this.color,
    this.clip = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double? width;
  final double radius;
  final Color? color;
  final bool clip;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      width: width,
      padding: padding,
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: color ?? p.panel,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: p.w06),
      ),
      child: child,
    );
  }
}

/// An inner surface: `background: var(--card); border-radius: 20px`.
class CardBox extends StatelessWidget {
  const CardBox({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = R.tile,
    this.color,
    this.border = true,
    this.onTap,
    this.width,
    this.height,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final bool border;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final content = Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? p.card,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: p.w06) : null,
      ),
      child: child,
    );
    if (onTap == null) return content;
    return Tappable(onTap: onTap, pressedScale: 0.985, child: content);
  }
}

/// The accent button: 64px tall, radius 20, near-black label.
class PrimaryButton extends StatefulWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.iconTrailing,
    this.height = 56,
    this.expand = false,
    this.enabled = true,
    this.color,
    this.foreground,
    this.radius = R.tile,
    this.fontSize = 16,
  });

  final String label;
  // An async action keeps the button busy, with a spinner, until it finishes.
  final FutureOr<void> Function()? onTap;
  final IconData? icon;
  final IconData? iconTrailing;
  final double height;
  final bool expand;
  final bool enabled;
  final Color? color;
  final Color? foreground;
  final double radius;
  final double fontSize;

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _busy = false;

  Future<void> _run() async {
    final result = widget.onTap!();
    if (result is! Future) return;
    setState(() => _busy = true);
    try {
      await result;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.label;
    final icon = widget.icon;
    final iconTrailing = widget.iconTrailing;
    final height = widget.height;
    final expand = widget.expand;
    final foreground = widget.foreground;
    final radius = widget.radius;
    final fontSize = widget.fontSize;
    final active = widget.enabled && widget.onTap != null;
    final fill = widget.color ?? Palette.accent;
    final button = Tappable(
      dimWhenDisabled: !_busy,
      onTap: active && !_busy ? _run : null,
      child: AnimatedContainer(
        duration: Motion.of(180),
        curve: Curves.easeOut,
        height: height,
        padding: EdgeInsets.symmetric(horizontal: icon == null ? 18 : 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? fill : fill.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            if (active)
              BoxShadow(color: fill.withValues(alpha: 0.55), blurRadius: 24, spreadRadius: -12, offset: const Offset(0, 10)),
          ],
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_busy) ...[
              SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2.2, color: foreground ?? Palette.onAccent),
              ),
              const SizedBox(width: 10),
            ] else if (icon != null) ...[
              Icon(
                icon,
                size: 20,
                color: foreground ?? Palette.onAccent,
              ),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  label,
                  maxLines: 1,
                  style: T.button.copyWith(
                    fontSize: fontSize,
                    color: foreground ?? Palette.onAccent,
                  ),
                ),
              ),
            ),
            if (iconTrailing != null) ...[
              const SizedBox(width: 10),
              Icon(
                iconTrailing,
                size: 20,
                color: foreground ?? Palette.onAccent,
              ),
            ],
          ],
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class SoftButton extends StatelessWidget {
  const SoftButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.height = 48,
    this.expand = false,
    this.active = false,
    this.fontSize = 14,
    this.foreground,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final double height;
  final bool expand;
  final bool active;
  final double fontSize;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Tappable(
      dimWhenDisabled: true,
      onTap: onTap,
      child: AnimatedContainer(
        duration: Motion.of(180),
        curve: Curves.easeOut,
        height: height,
        padding: EdgeInsets.symmetric(horizontal: icon == null ? 16 : 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? Palette.accent : p.w05,
          borderRadius: BorderRadius.circular(R.tile),
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 18,
                color: active ? Palette.onAccent : (foreground ?? p.t2),
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  label,
                  maxLines: 1,
                  style: T.label.copyWith(
                    fontSize: fontSize,
                    color: active
                        ? Palette.onAccent
                        : (foreground ?? p.t2),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GhostButton extends StatelessWidget {
  const GhostButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.height = 48,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final double height;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Tappable(
      dimWhenDisabled: true,
      onTap: onTap,
      child: Container(
        height: height,
        padding: EdgeInsets.symmetric(horizontal: icon == null ? 16 : 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(R.tile),
          border: Border.all(color: p.w10),
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: p.t2),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  label,
                  maxLines: 1,
                  style: T.label.copyWith(color: p.t2),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Tappable extends StatefulWidget {
  const Tappable({
    super.key,
    required this.child,
    this.onTap,
    this.dimWhenDisabled = false,
    this.pressedScale = 0.97,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool dimWhenDisabled;
  final double pressedScale;

  @override
  State<Tappable> createState() => _TappableState();
}

class _TappableState extends State<Tappable> {
  bool _down = false;
  bool _hover = false;
  DateTime _lastTap = DateTime(0);

  void _tap() {
    final now = DateTime.now();
    // A second touch within this window is the same press, not a new order line or a second payment.
    if (now.difference(_lastTap) < const Duration(milliseconds: 350)) return;
    _lastTap = now;
    widget.onTap?.call();
  }

  void _press(bool down) {
    if (_down != down && mounted) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final clickable = widget.onTap != null;
    final opacity = !clickable ? (widget.dimWhenDisabled ? 0.55 : 1.0) : (_down ? 0.88 : 1.0);
    // A small lift under the mouse, a firm press, and a short spring back on release.
    final lift = (1 - widget.pressedScale) * 0.35;
    final scale = Motion.calm || !clickable
        ? 1.0
        : _down
            ? widget.pressedScale - 0.01
            : (_hover ? 1 + lift : 1.0);
    return MouseRegion(
      cursor: clickable ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      // Pressed look on first contact: the tap recogniser holds its own down event back about 100 ms on touch screens.
      child: Listener(
        onPointerDown: clickable ? (_) => _press(true) : null,
        onPointerUp: clickable ? (_) => _press(false) : null,
        onPointerCancel: clickable ? (_) => _press(false) : null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: clickable ? _tap : null,
          onTapCancel: clickable ? () => _press(false) : null,
          child: AnimatedScale(
            scale: scale,
            duration: Motion.of(_down ? 70 : 350),
            curve: _down ? Curves.easeOutCubic : Motion.spring,
            child: AnimatedOpacity(
              opacity: opacity,
              duration: Motion.of(90),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

class PopIn extends StatelessWidget {
  const PopIn({super.key, required this.child});

  final Widget child;

  // Runs once when the child first appears; later rebuilds leave it in place.
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Motion.of(220),
        curve: Curves.easeOutBack,
        child: child,
        builder: (context, value, child) => Opacity(
          opacity: value.clamp(0, 1),
          child: Transform.scale(scale: 0.94 + 0.06 * value, child: child),
        ),
      );
}

enum PillTone { neutral, good, bad, warn, accent, info }

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.tone = PillTone.neutral,
    this.dot = false,
    this.icon,
    this.height = 26,
    this.fontSize = 12,
  });

  final String label;
  final PillTone tone;
  final bool dot;
  final IconData? icon;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final (bg, fg) = switch (tone) {
      PillTone.good => (p.good.withValues(alpha: 0.12), p.good),
      PillTone.bad => (p.bad.withValues(alpha: 0.12), p.bad),
      PillTone.warn => (
        const Color(0xFFF59E0B).withValues(alpha: 0.16),
        const Color(0xFFB45309),
      ),
      PillTone.accent => (
        Palette.accent.withValues(alpha: 0.14),
        Palette.accent,
      ),
      PillTone.info => (
        const Color(0xFF3B82F6).withValues(alpha: 0.12),
        const Color(0xFF2563EB),
      ),
      PillTone.neutral => (p.w06, p.t3),
    };
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(R.chip),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          if (icon != null) ...[
            Icon(icon, size: fontSize + 3, color: fg),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: T.tiny.copyWith(
              fontSize: fontSize,
              color: fg,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tabular figures, left-to-right isolated run, like the design's `.num`.
class Num extends StatelessWidget {
  const Num(
    this.value, {
    super.key,
    this.style,
    this.color,
    this.money = false,
  });

  final String value;
  final TextStyle? style;
  final Color? color;
  final bool money;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Text(
        value,
        textAlign: TextAlign.right,
        style: numStyle(style ?? T.body)
            .copyWith(color: color ?? style?.color ?? p.t1),
      ),
    );
  }
}

class MoneyText extends StatelessWidget {
  const MoneyText(
    this.amount, {
    super.key,
    this.style,
    this.color,
    this.symbol = false,
    this.grouping = true,
  });

  final Money amount;
  final TextStyle? style;
  final Color? color;
  final bool symbol;
  final bool grouping;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final base = style ?? T.money;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        if (symbol)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              'ج.م',
              style: T.tiny.copyWith(
                color: color ?? p.t4,
                fontSize: (base.fontSize ?? 14) * 0.62,
              ),
            ),
          ),
        Num(
          amount.format(grouping: grouping),
          style: base,
          color: color ?? base.color ?? p.t1,
        ),
      ],
    );
  }
}

/// Theme-aware tile tint: the pastel in light, the same hue folded into the
/// card colour in dark so tiles stay dark but keep their identity.
Color tileTint(BuildContext context, String seed) {
  final p = Palette.of(context);
  final base = Avatar.tintFor(seed).$1;
  if (!p.isDark) return base;
  return Color.alphaBlend(base.withValues(alpha: 0.16), p.card);
}

class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.initial,
    this.size = 48,
    this.tint,
    this.color,
    this.radius,
  });

  final String initial;
  final double size;
  final Color? tint;
  final Color? color;
  final double? radius;

  static const List<(Color, Color)> tints = [
    (Color(0xFFDCFCE7), Color(0xFF15803D)),
    (Color(0xFFDBEAFE), Color(0xFF1D4ED8)),
    (Color(0xFFFEE2E2), Color(0xFFB91C1C)),
    (Color(0xFFFEF3C7), Color(0xFFB45309)),
    (Color(0xFFF3E8FF), Color(0xFF7E22CE)),
    (Color(0xFFCFFAFE), Color(0xFF0E7490)),
  ];

  static (Color, Color) tintFor(String name) =>
      tints[name.codeUnits.fold<int>(0, (a, b) => a + b) % tints.length];

  @override
  Widget build(BuildContext context) {
    final pair = tintFor(initial);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: tint ?? pair.$1,
        borderRadius: BorderRadius.circular(radius ?? size * 0.34),
      ),
      child: Text(
        initial,
        style: T.label.copyWith(
          fontSize: size * 0.38,
          fontWeight: FontWeight.w600,
          color: color ?? pair.$2,
        ),
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.suffix,
    this.delta,
    this.deltaPositive = true,
    this.deltaLabel = 'مقارنة بأمس',
    this.trailing,
  });

  final String label;
  final String value;
  final String? suffix;
  final String? delta;
  final bool deltaPositive;
  final String deltaLabel;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return CardBox(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label, style: T.small.copyWith(color: p.t4)),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Num(value, style: T.moneyBig.copyWith(fontSize: 28, color: p.t1)),
              if (suffix != null)
                Padding(
                  padding: const EdgeInsets.only(right: 5),
                  child: Text(suffix!, style: T.tiny.copyWith(color: p.t4)),
                ),
            ],
          ),
          if (delta != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: (deltaPositive ? p.good : p.bad).withValues(
                      alpha: 0.12,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    delta!,
                    style: T.tiny.copyWith(
                      color: deltaPositive ? p.good : p.bad,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(deltaLabel, style: T.tiny.copyWith(color: p.t5)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class SearchBox extends StatelessWidget {
  const SearchBox({
    super.key,
    required this.hint,
    this.controller,
    this.onChanged,
    this.height = 48,
    this.width,
    this.trailing,
    this.autofocus = false,
  });

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final double height;
  final double? width;
  final Widget? trailing;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: p.w04,
        borderRadius: BorderRadius.circular(R.field),
        border: Border.all(color: p.w06),
      ),
      child: Row(
        children: [
          Icon(Icons.search, size: 20, color: p.t4),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              autofocus: autofocus,
              onChanged: onChanged,
              cursorColor: Palette.accent,
              style: T.body.copyWith(color: p.t1),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: T.body.copyWith(color: p.t4),
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class PosField extends StatefulWidget {
  const PosField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.hint,
    this.obscure = false,
    this.keyboardType,
    this.onChanged,
    this.height = 56,
    this.suffix,
    this.enabled = true,
    this.textAlign,
    this.style,
    this.hintStyle,
    this.latin = false,
    this.inputFormatters,
    this.autofocus = false,
    this.lines = 1,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final double height;
  final Widget? suffix;
  final bool enabled;
  final TextAlign? textAlign;
  final TextStyle? style;

  /// Overrides the placeholder style; the default is the muted body colour,
  /// which reads as a value next to a dark field label.
  final TextStyle? hintStyle;

  /// Latin-only input (codes, URLs, emails). The app shell is RTL, and a field
  /// that inherits RTL lays Latin characters out in reverse as they are typed,
  /// so these fields are pinned to LTR. Numeric keyboards get this too.
  final bool latin;
  final List<TextInputFormatter>? inputFormatters;
  final bool autofocus;
  final int lines;

  static bool _latinKeyboard(TextInputType? type) {
    if (type == null) return false;
    return type.index == TextInputType.number.index ||
        type.index == TextInputType.phone.index ||
        type.index == TextInputType.emailAddress.index ||
        type.index == TextInputType.url.index ||
        type.index == TextInputType.datetime.index;
  }

  @override
  State<PosField> createState() => _PosFieldState();
}

class _PosFieldState extends State<PosField> {
  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refocus);
  }

  @override
  void didUpdateWidget(covariant PosField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode == widget.focusNode) return;
    (oldWidget.focusNode ?? _ownFocus)?.removeListener(_refocus);
    _focus.addListener(_refocus);
  }

  @override
  void dispose() {
    _focus.removeListener(_refocus);
    _ownFocus?.dispose();
    super.dispose();
  }

  void _refocus() => setState(() {});

  // Number fields used to take letters, which then failed to parse on save.
  static List<TextInputFormatter>? _numberOnly(TextInputType? type) {
    if (type == null || type.index != TextInputType.number.index) return null;
    return [DigitsOnly(decimal: type.decimal ?? false)];
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final label = widget.label;
    final controller = widget.controller;
    final hint = widget.hint;
    final enabled = widget.enabled;
    final suffix = widget.suffix;
    final ltrInput = widget.latin || PosField._latinKeyboard(widget.keyboardType);
    final focused = _focus.hasFocus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: T.small.copyWith(color: focused ? Palette.accent : p.t4)),
        const SizedBox(height: 8),
        AnimatedContainer(
          duration: Motion.of(160),
          curve: Curves.easeOut,
          height: widget.lines > 1 ? null : widget.height,
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: widget.lines > 1 ? 12 : 0),
          decoration: BoxDecoration(
            color: !enabled ? p.w03 : (focused ? p.card : p.w04),
            borderRadius: BorderRadius.circular(R.field),
            border: Border.all(color: focused ? Palette.accent : p.w06, width: focused ? 1.6 : 1),
            boxShadow: [
              if (focused) BoxShadow(color: Palette.accent.withValues(alpha: 0.14), blurRadius: 0, spreadRadius: 3),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  autofocus: widget.autofocus,
                  focusNode: _focus,
                  textDirection: ltrInput ? TextDirection.ltr : null,
                  enabled: enabled,
                  obscureText: widget.obscure,
                  keyboardType: widget.keyboardType,
                  inputFormatters: widget.inputFormatters ?? _numberOnly(widget.keyboardType),
                  minLines: widget.lines,
                  maxLines: widget.lines > 1 ? widget.lines + 4 : 1,
                  onChanged: widget.onChanged,
                  textAlign: widget.textAlign ?? (ltrInput ? TextAlign.left : TextAlign.right),
                  cursorColor: Palette.accent,
                  style: widget.style ?? T.body.copyWith(color: p.t1),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: hint,
                    hintStyle: widget.hintStyle ?? T.body.copyWith(color: p.t4),
                  ),
                ),
              ),
              if (suffix != null) suffix,
            ],
          ),
        ),
      ],
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    // Shrink-wraps so the label can sit inside a Row that also has flexible
    // children; an Expanded here needs a bounded width and throws there.
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(text, style: T.label.copyWith(color: p.t3)),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
  }
}

class DeltaChip extends StatelessWidget {
  const DeltaChip({super.key, required this.value, required this.positive});

  final String value;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: (positive ? p.good : p.bad).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        value,
        style: T.tiny.copyWith(
          color: positive ? p.good : p.bad,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class PosSwitch extends StatelessWidget {
  const PosSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.width = 52,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final double width;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Tappable(
      dimWhenDisabled: true,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: width,
        height: 30,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? Palette.accent : p.off,
          borderRadius: BorderRadius.circular(R.pill),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 150),
          alignment: value ? Alignment.centerLeft : Alignment.centerRight,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: value ? Palette.onAccent : p.panel,
              borderRadius: BorderRadius.circular(R.pill),
            ),
          ),
        ),
      ),
    );
  }
}

/// Navigation rail on the far side of an RTL layout: logo, destinations, user.
class SideRail extends StatelessWidget {
  const SideRail({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelect,
    this.userInitial,
    this.userName,
    this.onUserTap,
    this.onThemeToggle,
    this.dark = false,
    this.onOfflineToggle,
    this.workOffline = false,
    this.onLock,
    this.width = 72,
  });

  final List<({IconData icon, String label})> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final String? userInitial;
  final String? userName;
  final VoidCallback? onUserTap;
  final VoidCallback? onThemeToggle;
  final bool dark;
  final VoidCallback? onOfflineToggle;
  final bool workOffline;
  final VoidCallback? onLock;
  final double width;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Palette.accent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.storefront_outlined,
              size: 24,
              color: Palette.onAccent,
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: LayoutBuilder(
              // On a 768-high screen the last pages (shift, settings) sat below the fold with no hint to scroll.
              builder: (context, constraints) {
                final slot = (constraints.maxHeight / items.length).clamp(34.0, 54.0);
                return SingleChildScrollView(
                  child: Column(
                    children: [
                      for (var i = 0; i < items.length; i++)
                        Padding(
                          padding: EdgeInsets.only(bottom: slot - 48 > 0 ? slot - 48 : 0),
                          child: _RailButton(
                            icon: items[i].icon,
                            label: items[i].label,
                            active: i == currentIndex,
                            size: slot >= 48 ? 44 : slot - 4,
                            onTap: () => onSelect(i),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          if (onOfflineToggle != null)
            _RailButton(
              icon: workOffline ? Icons.cloud_off_outlined : Icons.cloud_done_outlined,
              label: workOffline ? 'يعمل بدون إنترنت · اضغط للاتصال' : 'متصل · اضغط للعمل بدون إنترنت',
              active: workOffline,
              color: workOffline ? const Color(0xFFB45309) : null,
              onTap: onOfflineToggle!,
            ),
          if (onThemeToggle != null)
            _RailButton(
              icon: dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              label: dark ? 'الوضع النهاري' : 'الوضع الليلي',
              onTap: onThemeToggle!,
            ),
          if (onLock != null)
            _RailButton(icon: Icons.lock_outline, label: 'قفل', onTap: onLock!),
          const SizedBox(height: 8),
          if (userInitial != null)
            Tappable(
              dimWhenDisabled: true,
              onTap: onUserTap,
              child: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: p.w05,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  userInitial!,
                  style: T.label.copyWith(
                    color: p.t2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RailButton extends StatefulWidget {
  const _RailButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
    this.size = 44,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
  final double size;
  final Color? color;

  @override
  State<_RailButton> createState() => _RailButtonState();
}

class _RailButtonState extends State<_RailButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final tint = widget.color ?? Palette.accent;
    final bg = widget.active
        ? tint.withValues(alpha: 0.14)
        : (_hover ? p.w06 : Colors.transparent);
    return Tooltip(
      message: widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Tappable(
          onTap: widget.onTap,
          pressedScale: 0.9,
          child: AnimatedContainer(
            duration: Motion.of(180),
            curve: Curves.easeOutCubic,
            width: 44,
            height: widget.size,
            margin: const EdgeInsets.symmetric(vertical: 2),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: AnimatedScale(
              scale: widget.active ? 1.12 : 1,
              duration: Motion.of(240),
              curve: Curves.easeOutBack,
              child: Icon(
                widget.icon,
                size: 22,
                color: widget.active ? tint : p.t3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The design's three-or-four step trail, used by Activate and Installer.
class StepTrail extends StatelessWidget {
  const StepTrail({super.key, required this.steps, required this.current});

  final List<String> steps;
  final int current;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0)
            Container(
              width: 64,
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              color: i <= current
                  ? Palette.accent.withValues(alpha: 0.5)
                  : p.w10,
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == current
                      ? Palette.accent
                      : (i < current
                            ? Palette.accent.withValues(alpha: 0.2)
                            : p.w06),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${i + 1}',
                  style: T.tiny.copyWith(
                    fontWeight: FontWeight.w600,
                    color: i == current ? Palette.onAccent : p.t3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                steps[i],
                style: T.small.copyWith(
                  color: i == current ? p.t1 : p.t4,
                  fontWeight: i == current ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Numeric keypad used by the PIN pad and the cashier's amount entry.
class KeyPad extends StatelessWidget {
  const KeyPad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.onClear,
    this.keyHeight = 76,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;
  final VoidCallback? onClear;
  final double keyHeight;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    Widget key(
      String label,
      VoidCallback onTap, {
      Widget? child,
      String? aria,
    }) {
      return Semantics(
        label: aria ?? label,
        button: true,
        child: Tappable(
          dimWhenDisabled: true,
          onTap: onTap,
          child: Container(
            height: keyHeight,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.w05,
              borderRadius: BorderRadius.circular(R.card),
            ),
            child:
                child ??
                Num(
                  label,
                  style: T.h2.copyWith(
                    fontSize: 26,
                    fontWeight: FontWeight.w400,
                  ),
                ),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (final row in const [
          ['1', '2', '3'],
          ['4', '5', '6'],
          ['7', '8', '9'],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                for (var i = 0; i < row.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(child: key(row[i], () => onDigit(row[i]))),
                ],
              ],
            ),
          ),
        Row(
          children: [
            Expanded(
              child: key(
                'مسح',
                onClear ?? () {},
                aria: 'مسح الكل',
                child: Text(
                  'مسح',
                  style: T.h3.copyWith(fontSize: 20, color: p.t1),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: key('0', () => onDigit('0'))),
            const SizedBox(width: 12),
            Expanded(
              child: key(
                'حذف',
                onBackspace,
                aria: 'حذف رقم',
                child: Icon(Icons.backspace_outlined, size: 24, color: p.t1),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 34, color: p.t5),
          const SizedBox(height: 10),
          Text(message, style: T.small.copyWith(color: p.t4)),
        ],
      ),
    );
  }
}

class ConnectionDot extends StatelessWidget {
  const ConnectionDot({super.key, required this.online, this.size = 9});

  final bool online;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final color = online ? const Color(0xFF4ADE80) : p.t5;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.14), spreadRadius: 5),
        ],
      ),
    );
  }
}

/// Copy-to-clipboard-free plain text field behaviour for numbers: only digits.
class DigitsOnly extends TextInputFormatter {
  const DigitsOnly({this.decimal = false});

  final bool decimal;

  static const _eastern = '٠١٢٣٤٥٦٧٨٩';

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final out = StringBuffer();
    for (final char in newValue.text.split('')) {
      final eastern = _eastern.indexOf(char);
      if (eastern >= 0) {
        out.write(eastern);
      } else if ('0123456789'.contains(char)) {
        out.write(char);
      } else if (decimal && (char == '.' || char == ',' || char == '٫')) {
        out.write('.');
      }
    }
    final filtered = out.toString();
    if (decimal && '.'.allMatches(filtered).length > 1) return oldValue;
    if (filtered == newValue.text) return newValue;
    return TextEditingValue(
      text: filtered,
      selection: TextSelection.collapsed(offset: filtered.length),
    );
  }
}

// SUMMARY
// Shared building blocks for every screen: buttons that react to presses and wait on their
// action, input fields that highlight while typing and keep number fields to digits, panels,
// cards, pills, the keypad and the small animations used across the till.
