import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../controllers/activation_controller.dart';
import 'activate_view.dart';
import 'join_tab.dart';
import 'pair_qr_tab.dart';

enum _Way { scan, code, join }

class ActivationTabs extends ConsumerStatefulWidget {
  const ActivationTabs({super.key});

  @override
  ConsumerState<ActivationTabs> createState() => _ActivationTabsState();
}

class _ActivationTabsState extends ConsumerState<ActivationTabs> {
  _Way _way = _Way.scan;
  bool _editingServer = false;
  late final TextEditingController _server =
      TextEditingController(text: ref.read(activationProvider).serverUrl);

  @override
  void dispose() {
    _server.dispose();
    super.dispose();
  }

  static List<String> _steps(_Way way) => switch (way) {
        _Way.scan => const [
            'افتح تطبيق iCodet Owner على موبايل المالك.',
            'اختر إضافة جهاز، ثم امسح الكود الظاهر على الشاشة.',
            'يتفعّل هذا الجهاز تلقائيًا خلال ثوانٍ.',
          ],
        _Way.code => const [
            'من لوحة التحكم افتح الإعدادات ثم MultiPOS، وأنشئ كود تفعيل.',
            'اكتب الكود في الخانة الظاهرة.',
            'اضغط «تفعيل الجهاز».',
          ],
        _Way.join => const [
            'اطلب كود الفرع من المالك.',
            'اكتبه في الخانة واضغط «طلب الانضمام».',
            'يوافق المالك من تطبيقه، فيتفعّل الجهاز.',
          ],
      };

  void _saveServer() {
    ref.read(activationProvider.notifier).setServer(_server.text.trim());
    setState(() => _editingServer = false);
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final state = ref.watch(activationProvider);
    final controller = ref.read(activationProvider.notifier);

    final method = switch (_way) {
      // Keyed by server so a changed address opens a new request against it.
      _Way.scan => PairQrTab(key: ValueKey('scan ${state.serverUrl}'), serverUrl: state.serverUrl),
      _Way.code => ActivateView(
          state: state,
          onCodeChanged: controller.setCode,
          onActivate: controller.activate,
        ),
      _Way.join => JoinTab(key: ValueKey('join ${state.serverUrl}'), serverUrl: state.serverUrl),
    };
    final steps = _steps(_way);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: p.isDark ? [p.bg, p.panel] : const [Color(0xFFFBFBFA), Color(0xFFF7EEDB)],
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 20, 32, 0),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset('assets/icon/app.png', width: 34, height: 34),
                  ),
                  const SizedBox(width: 10),
                  Text('iCodet POS', style: T.h3.copyWith(color: p.t1, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  SizedBox(
                    width: 420,
                    child: _ServerLine(
                      server: state.serverUrl,
                      editing: _editingServer,
                      controller: _server,
                      onEdit: () => setState(() => _editingServer = true),
                      onSave: _saveServer,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 36, 24, 32),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 820),
                    child: Column(
                      children: [
                        _Rise(order: 0, child: _Badge()),
                        const SizedBox(height: 22),
                        _Rise(
                          order: 1,
                          child: Text(
                            'اربط جهازك\nوابدأ البيع.',
                            textAlign: TextAlign.center,
                            style: T.h1.copyWith(fontSize: 60, height: 1.15, color: p.t1),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _Rise(
                          order: 2,
                          child: Text(
                            'اختر طريقة ربط هذا الجهاز بفرعك. يلزم الاتصال بالإنترنت مرة واحدة فقط.',
                            textAlign: TextAlign.center,
                            style: T.body.copyWith(fontSize: 19, fontWeight: FontWeight.w500, color: p.t3),
                          ),
                        ),
                        const SizedBox(height: 28),
                        _Rise(
                          order: 3,
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (final (way, icon, title) in const [
                                (_Way.scan, Icons.qr_code_2_rounded, 'مسح من تطبيق المالك'),
                                (_Way.code, Icons.password_rounded, 'كود التفعيل'),
                                (_Way.join, Icons.group_add_outlined, 'طلب انضمام'),
                              ])
                                _WayPill(
                                  icon: icon,
                                  title: title,
                                  selected: _way == way,
                                  onTap: () => setState(() => _way = way),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        _Rise(
                          order: 4,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.fromLTRB(32, 32, 32, 26),
                            decoration: BoxDecoration(
                              color: p.raised,
                              borderRadius: BorderRadius.circular(R.card),
                              border: Border.all(color: p.w06),
                              boxShadow: [
                                BoxShadow(color: p.shadow, blurRadius: 48, spreadRadius: -24, offset: const Offset(0, 24)),
                              ],
                            ),
                            child: Column(
                              children: [
                                AnimatedSwitcher(
                                  duration: Motion.of(260),
                                  switchInCurve: Motion.settle,
                                  child: KeyedSubtree(key: ValueKey(_way), child: method),
                                ),
                                const SizedBox(height: 24),
                                Divider(height: 1, color: p.w06),
                                const SizedBox(height: 18),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (var i = 0; i < steps.length; i++) ...[
                                      if (i > 0) const SizedBox(width: 16),
                                      Expanded(child: _Step(number: i + 1, text: steps[i])),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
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

class _Rise extends StatelessWidget {
  const _Rise({required this.order, required this.child});

  final int order;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Staggered like hyv.me's hero: each block fades in and rises a little after the one above it.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Motion.of(700 + order * 90),
      curve: Interval(order * 0.08, 1, curve: const Cubic(0.2, 0.7, 0.2, 1)),
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * 18), child: child),
      ),
      child: child,
    );
  }
}

class _Badge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(5, 5, 14, 5),
      decoration: BoxDecoration(
        color: p.raised,
        borderRadius: BorderRadius.circular(R.pill),
        border: Border.all(color: p.w08),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(color: Palette.amber, borderRadius: BorderRadius.circular(R.pill)),
            child: Text('iCodet', style: T.tiny.copyWith(color: Palette.brand, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 10),
          Text('نقطة بيع تعمل بالإنترنت وبدونه', style: T.small.copyWith(color: p.t2, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _WayPill extends StatelessWidget {
  const _WayPill({required this.icon, required this.title, required this.selected, required this.onTap});

  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final fill = selected ? Palette.accent : p.raised;
    final ink = selected ? Palette.onAccent : p.t1;
    return Tappable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Motion.of(250),
        curve: Motion.settle,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(R.chip + 2),
          border: Border.all(color: selected ? fill : p.w08),
          boxShadow: [
            if (selected)
              BoxShadow(color: fill.withValues(alpha: 0.55), blurRadius: 24, spreadRadius: -12, offset: const Offset(0, 10)),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: ink),
            const SizedBox(width: 10),
            Text(title, style: T.label.copyWith(color: ink, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: p.w06, shape: BoxShape.circle),
          child: Text('$number', style: T.tiny.copyWith(color: p.t2, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: T.small.copyWith(color: p.t3, height: 1.5))),
      ],
    );
  }
}

class _ServerLine extends StatelessWidget {
  const _ServerLine({
    required this.server,
    required this.editing,
    required this.controller,
    required this.onEdit,
    required this.onSave,
  });

  final String server;
  final bool editing;
  final TextEditingController controller;
  final VoidCallback onEdit;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    if (editing) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(child: PosField(label: 'عنوان السيرفر', controller: controller, latin: true, height: 48, autofocus: true)),
          const SizedBox(width: 10),
          SoftButton(label: 'حفظ', active: true, onTap: onSave),
        ],
      );
    }
    final host = Uri.tryParse(server)?.host ?? '';
    return Row(
      children: [
        Icon(Icons.dns_outlined, size: 16, color: p.t4),
        const SizedBox(width: 8),
        Text('السيرفر:', style: T.small.copyWith(color: p.t4)),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            host.isEmpty ? server : host,
            textDirection: TextDirection.ltr,
            style: T.small.copyWith(color: p.t2),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 10),
        Tappable(
          onTap: onEdit,
          child: Text('تغيير', style: T.small.copyWith(color: Palette.accent, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}

// SUMMARY
// The welcome screen that links a till to a branch: a headline, three ways to link (scan from the owner
// app, an activation code, or a join request), the chosen way's form and steps in one card, and the
// server address at the top with a way to change it.
