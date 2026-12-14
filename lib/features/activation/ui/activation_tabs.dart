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

    final main = Panel(
      padding: const EdgeInsets.fromLTRB(48, 40, 48, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('ربط الجهاز بالفرع', style: T.h1.copyWith(fontSize: 30, color: p.t1)),
          const SizedBox(height: 8),
          Text(
            'اختر طريقة ربط هذا الجهاز بفرعك. يلزم الاتصال بالإنترنت مرة واحدة فقط.',
            style: T.body.copyWith(color: p.t3),
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              for (final (way, icon, title, note) in const [
                (_Way.scan, Icons.qr_code_2_rounded, 'مسح من تطبيق المالك', 'الأسرع'),
                (_Way.code, Icons.password_rounded, 'كود التفعيل', 'من لوحة التحكم'),
                (_Way.join, Icons.group_add_outlined, 'طلب انضمام', 'بكود الفرع'),
              ]) ...[
                if (way != _Way.scan) const SizedBox(width: 12),
                Expanded(
                  child: _WayCard(
                    icon: icon,
                    title: title,
                    note: note,
                    selected: _way == way,
                    onTap: () => setState(() => _way = way),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 28),
          Expanded(
            child: AnimatedSwitcher(
              duration: Motion.of(220),
              switchInCurve: Curves.easeOut,
              child: KeyedSubtree(
                key: ValueKey(_way),
                child: Center(child: SingleChildScrollView(child: method)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _ServerLine(
            server: state.serverUrl,
            editing: _editingServer,
            controller: _server,
            onEdit: () => setState(() => _editingServer = true),
            onSave: _saveServer,
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: p.bg,
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: LayoutBuilder(
          // The main panel keeps its place in the tree, so resizing never restarts a pairing request.
          builder: (context, box) => Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: main),
              if (box.maxWidth >= 1000) ...[
                const SizedBox(width: 12),
                SizedBox(width: 420, child: _GuidePanel(way: _way)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WayCard extends StatelessWidget {
  const _WayCard({
    required this.icon,
    required this.title,
    required this.note,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String note;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Tappable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Motion.of(180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: selected ? Palette.accent.withValues(alpha: 0.08) : p.w03,
          borderRadius: BorderRadius.circular(R.tile),
          border: Border.all(color: selected ? Palette.accent : p.w06, width: selected ? 1.6 : 1),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: Motion.of(180),
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: selected ? Palette.accent : p.w05,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 22, color: selected ? Palette.onAccent : p.t2),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: T.label.copyWith(color: p.t1), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(note, style: T.small.copyWith(color: selected ? Palette.accent : p.t4)),
                ],
              ),
            ),
          ],
        ),
      ),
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

class _GuidePanel extends StatelessWidget {
  const _GuidePanel({required this.way});

  final _Way way;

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

  @override
  Widget build(BuildContext context) {
    final steps = _steps(way);
    return Panel(
      color: Palette.accent,
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Palette.onAccent, borderRadius: BorderRadius.circular(16)),
            child: Image.asset('assets/icon/app.png', width: 44, height: 44),
          ),
          const Spacer(),
          Text(
            'نقطة بيع تعمل\nبالإنترنت وبدونه.',
            style: T.h1.copyWith(fontSize: 34, height: 1.3, color: Palette.onAccent),
          ),
          const SizedBox(height: 32),
          Text('كيف أربط الجهاز؟', style: T.label.copyWith(color: Palette.onAccent.withValues(alpha: 0.75))),
          const SizedBox(height: 14),
          AnimatedSwitcher(
            duration: Motion.of(220),
            child: Column(
              key: ValueKey(way),
              children: [
                for (var i = 0; i < steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: Palette.onAccent.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                          ),
                          child: Text('${i + 1}', style: T.small.copyWith(color: Palette.onAccent)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            steps[i],
                            style: T.body.copyWith(color: Palette.onAccent, fontSize: 14.5, height: 1.6),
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

// SUMMARY
// The device activation screen: three ways to link this till to a branch (scan from the owner app,
// an activation code, or a join request), the steps for the chosen way beside them, and the server
// address shown at the bottom with a way to change it.
