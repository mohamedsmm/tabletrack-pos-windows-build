import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../domain/activation_state.dart';

class ActivateView extends StatefulWidget {
  const ActivateView({
    super.key,
    required this.state,
    required this.onCodeChanged,
    required this.onActivate,
  });

  final ActivationState state;
  final ValueChanged<String> onCodeChanged;
  final Future<bool> Function() onActivate;

  @override
  State<ActivateView> createState() => _ActivateViewState();
}

class _ActivateViewState extends State<ActivateView> {
  // One controller for the life of the screen: rebuilding it per keystroke put the caret back at 0.
  late final TextEditingController _code = TextEditingController(text: widget.state.code);

  @override
  void didUpdateWidget(covariant ActivateView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.code != _code.text) _code.text = widget.state.code;
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final p = Palette.of(context);
    return SizedBox(
      width: 460,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PosField(
            label: 'كود التفعيل',
            controller: _code,
            onChanged: widget.onCodeChanged,
            latin: true,
            height: 64,
            hint: 'XXXX-XXXX',
            textAlign: TextAlign.center,
            style: T.h2.copyWith(
              letterSpacing: 6,
              color: p.t1,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: state.loading ? 'جارٍ التفعيل…' : 'تفعيل الجهاز',
            icon: Icons.link_rounded,
            height: 58,
            expand: true,
            enabled: state.canSubmit,
            onTap: widget.onActivate,
          ),
          if (state.error != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.bad.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(R.chip),
              ),
              child: Text(state.error!, style: T.small.copyWith(color: p.bad)),
            ),
          ],
        ],
      ),
    );
  }
}

// SUMMARY
// The activation-code way of linking a till: the code field, the activate button that waits on the
// server, and the server's reason when activation fails.
