import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';

class DevicesScreen extends ConsumerStatefulWidget {
  const DevicesScreen({super.key});

  @override
  ConsumerState<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends ConsumerState<DevicesScreen> {
  String? _code;
  bool _loading = false;

  Future<void> _generate() async {
    final services = ref.read(servicesProvider);
    setState(() => _loading = true);
    try {
      final data = await services.api.post('/pos/multi-pos/activation-codes');
      final map = data is Map ? data : const {};
      setState(() => _code = map['code']?.toString());
    } catch (_) {
      setState(() => _code = null);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final session = ref.watch(sessionProvider);
    final online = ref.watch(connectivityProvider);
    return Row(
      children: [
        SizedBox(
          width: 360,
          child: Panel(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(session.machineAlias ?? 'جهاز الكاشير 1',
                        style: T.h2.copyWith(color: p.t1)),
                    const Spacer(),
                    StatusPill(
                      label: online ? 'متصل' : 'بدون اتصال',
                      tone: online ? PillTone.good : PillTone.bad,
                      dot: true,
                    ),
                  ],
                ),
                Text('كاشير · الجهاز الرئيسي · هذا الجهاز',
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11.5)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: _Tile(label: 'عنوان الشبكة', value: '192.168.1.20')),
                    const SizedBox(width: 8),
                    Expanded(child: _Tile(label: 'حرف أرقام الطلبات', value: 'A')),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(child: _Tile(label: 'آخر اتصال', value: 'الآن')),
                    const SizedBox(width: 8),
                    Expanded(child: _Tile(label: 'بانتظار الرفع', value: '0')),
                  ],
                ),
                const SizedBox(height: 14),
                CardBox(
                  child: Text(
                    'الجهاز الرئيسي يجمع طلبات كل الأجهزة ويرسل التذاكر لشاشات المطبخ، وهو المسؤول عن الرفع للسيرفر. يُفضل أن يكون جهازًا ثابتًا لا يُغلق.',
                    style: T.small.copyWith(color: p.t4, height: 1.8, fontSize: 12),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(R.tile),
                    border: Border.all(color: p.w10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('إضافة جهاز جديد', style: T.h3.copyWith(color: p.t1)),
                      const SizedBox(height: 4),
                      Text('على الجهاز الجديد اختر «انضم لفرع موجود» واكتب الكود.',
                          style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                      const SizedBox(height: 12),
                      Center(
                        child: Num(
                          _code ?? '— — —',
                          style: T.moneyBig.copyWith(fontSize: 34, letterSpacing: 4),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Center(
                        child: Text(_code == null ? 'اضغط «كود جديد» لجلب كود من السيرفر' : 'كود من السيرفر',
                            style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                      ),
                      const SizedBox(height: 10),
                      GhostButton(
                        label: _loading ? 'جارٍ التوليد…' : 'كود جديد',
                        height: 44,
                        expand: true,
                        onTap: _generate,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Panel(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('أجهزة الفرع', style: T.h1.copyWith(color: p.t1)),
                        Text('متصلة ببعض عبر شبكة المطعم المحلية، حتى بدون إنترنت.',
                            style: T.tiny.copyWith(color: p.t4, fontSize: 11.5)),
                      ],
                    ),
                    const Spacer(),
                    SoftButton(label: 'قطع الإنترنت', height: 40, onTap: () {}),
                    const SizedBox(width: 6),
                    SoftButton(label: 'إيقاف الجهاز الرئيسي', height: 40, onTap: () {}),
                  ],
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: p.card,
                      borderRadius: BorderRadius.circular(R.tile),
                      border: Border.all(color: p.w06),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: p.panel,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: p.w08),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDBEAFE),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('السيرفر', style: T.small.copyWith(color: p.t1)),
                                    Text(session.baseUrl ?? 'dashboard.tabletrack.app',
                                        style: T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.center,
                          child: FractionallySizedBox(
                            widthFactor: 0.5,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: p.panel,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: Palette.accent, width: 1.5),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(session.machineAlias ?? 'جهاز الكاشير 1',
                                              style: T.small.copyWith(color: p.t1)),
                                          Text('الجهاز الرئيسي · متصل',
                                              style: T.tiny.copyWith(
                                                  color: p.good, fontSize: 10.5)),
                                        ],
                                      ),
                                      const SizedBox(width: 10),
                                      Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: Palette.accent,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                for (final device in const [
                                  ('جهاز الكاشير 2', true),
                                  ('شاشة المطبخ', true),
                                  ('شاشة البار', false),
                                  ('تابلت كريم', true),
                                ])
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 10),
                                        decoration: BoxDecoration(
                                          color: p.panel,
                                          borderRadius: BorderRadius.circular(14),
                                          border: Border.all(color: p.w06),
                                        ),
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 26,
                                              height: 26,
                                              decoration: BoxDecoration(
                                                color: p.w05,
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(device.$1,
                                                      maxLines: 1,
                                                      overflow: TextOverflow.ellipsis,
                                                      style: T.tiny.copyWith(
                                                          color: p.t1, fontSize: 11)),
                                                  Text(
                                                    device.$2 ? 'متصل' : 'غير متصل',
                                                    style: T.tiny.copyWith(
                                                      color: device.$2 ? p.good : p.t5,
                                                      fontSize: 10,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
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
}

class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: p.w06),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: T.tiny.copyWith(color: p.t4, fontSize: 10.5)),
          const SizedBox(height: 2),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: T.label.copyWith(color: p.t1, fontSize: 12.5)),
        ],
      ),
    );
  }
}
