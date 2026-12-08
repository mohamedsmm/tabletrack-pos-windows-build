import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../domain/activation_state.dart';

class ActivateView extends StatefulWidget {
  const ActivateView({
    super.key,
    required this.state,
    required this.onServerChanged,
    required this.onCodeChanged,
    required this.onActivate,
  });

  final ActivationState state;
  final ValueChanged<String> onServerChanged;
  final ValueChanged<String> onCodeChanged;
  final Future<bool> Function() onActivate;

  @override
  State<ActivateView> createState() => _ActivateViewState();
}

class _ActivateViewState extends State<ActivateView> {
  // One controller per field for the life of the screen. Rebuilding a
  // TextEditingController on every keystroke put the caret back at offset 0,
  // so each new character landed in front of the previous one and a typed
  // activation code reached the server reversed.
  late final TextEditingController _serverController =
      TextEditingController(text: widget.state.serverUrl);
  late final TextEditingController _codeController =
      TextEditingController(text: widget.state.code);

  @override
  void didUpdateWidget(covariant ActivateView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.serverUrl != _serverController.text) {
      _serverController.text = widget.state.serverUrl;
    }
    if (widget.state.code != _codeController.text) {
      _codeController.text = widget.state.code;
    }
  }

  @override
  void dispose() {
    _serverController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final onServerChanged = widget.onServerChanged;
    final onCodeChanged = widget.onCodeChanged;
    final onActivate = widget.onActivate;
    final p = Palette.of(context);
    final serverController = _serverController;
    final codeController = _codeController;

    return Scaffold(
      backgroundColor: p.bg,
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Panel(
                padding: const EdgeInsets.symmetric(horizontal: 56, vertical: 32),
                child: Column(
                  children: [
                    const Spacer(),
                    const StepTrail(
                      steps: ['الربط', 'تحميل البيانات', 'جاهز'],
                      current: 0,
                    ),
                    const SizedBox(height: 28),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text('ربط الجهاز بالفرع',
                          style: T.h1.copyWith(fontSize: 30, color: p.t1)),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'أنشئ كود التفعيل من الداشبورد: Settings ← MultiPOS Settings ← '
                      'Generate activation code، ثم اكتبه هنا. يلزم الإنترنت مرة واحدة فقط.',
                      style: T.body.copyWith(color: p.t4, height: 1.8),
                    ),
                    const SizedBox(height: 30),
                    SizedBox(
                      width: 520,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PosField(
                            label: 'عنوان السيرفر',
                            controller: serverController,
                            onChanged: onServerChanged,
                            latin: true,
                            textAlign: TextAlign.left,
                            style: T.body.copyWith(color: p.t2, fontSize: 14),
                          ),
                          const SizedBox(height: 18),
                          PosField(
                            label: 'كود التفعيل',
                            controller: codeController,
                            onChanged: onCodeChanged,
                            latin: true,
                            height: 64,
                            hint: 'XXXX-XXXX',
                            textAlign: TextAlign.center,
                            style: T.h2.copyWith(
                              letterSpacing: 6,
                              color: p.t2,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          const SizedBox(height: 20),
                          PrimaryButton(
                            label: state.loading ? 'جارٍ التفعيل…' : 'تفعيل الجهاز',
                            height: 62,
                            expand: true,
                            enabled: state.canSubmit,
                            onTap: () => onActivate(),
                          ),
                          if (state.error != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: p.bad.withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(R.chip),
                              ),
                              child: Text(state.error!,
                                  style: T.small.copyWith(color: p.bad)),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Spacer(flex: 2),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 470,
              child: Panel(
                color: Palette.accent,
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Spacer(),
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0A0A0B),
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      'شغّال بالإنترنت\nومن غيره.',
                      style: T.h1.copyWith(
                        fontSize: 40,
                        height: 1.25,
                        color: const Color(0xFF0A0A0B),
                      ),
                    ),
                    const SizedBox(height: 26),
                    for (final line in const [
                      'البيع والطباعة والدرج تعمل بدون إنترنت.',
                      'الطلبات تُرفع للسيرفر تلقائيًا عند عودة الاتصال.',
                      'المنيو والأسعار تنزل من لوحة التحكم.',
                    ])
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Row(
                          children: [
                            Container(
                              width: 20,
                              height: 20,
                              decoration: BoxDecoration(
                                color: const Color(0x55FFFFFF),
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                line,
                                style: T.body.copyWith(
                                  color: const Color(0xFF0A0A0B),
                                  fontSize: 14.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const Spacer(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
