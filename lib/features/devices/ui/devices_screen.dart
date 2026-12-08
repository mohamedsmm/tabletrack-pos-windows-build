import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/lan/lan_models.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../lan/controllers/lan_controller.dart';

class DevicesScreen extends ConsumerStatefulWidget {
  const DevicesScreen({super.key});

  @override
  ConsumerState<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends ConsumerState<DevicesScreen> {
  String? _code;
  String? _error;
  bool _loading = false;

  Future<void> _generate() async {
    final services = ref.read(servicesProvider);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await services.api.post('/pos/multi-pos/activation-codes');
      final map = data is Map ? data : const {};
      setState(() => _code = map['code']?.toString());
    } on ApiException catch (error) {
      setState(() {
        _code = null;
        _error = cashierMessage(error);
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final session = ref.watch(sessionProvider);
    final online = ref.watch(connectivityProvider);
    final lan = ref.watch(lanProvider);
    final role = switch (lan.config.role) {
      LanRole.hub => 'الجهاز الرئيسي',
      LanRole.client => 'جهاز فرعي',
      LanRole.none => 'غير مربوط بأجهزة أخرى',
    };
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
                    Expanded(
                      child: Text(session.machineAlias ?? 'هذا الجهاز',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: T.h2.copyWith(color: p.t1)),
                    ),
                    StatusPill(
                      label: online ? 'متصل' : 'بدون اتصال',
                      tone: online ? PillTone.good : PillTone.bad,
                      dot: true,
                    ),
                  ],
                ),
                Text('هذا الجهاز', style: T.tiny.copyWith(color: p.t4, fontSize: 11.5)),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: _Tile(label: 'دوره على الشبكة', value: role)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _Tile(
                        label: 'بانتظار الرفع',
                        value: lan.config.role == LanRole.hub ? '${lan.pendingUploads}' : '—',
                      ),
                    ),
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
                        child: Text(_error ?? (_code == null ? 'اضغط «كود جديد» لجلب كود من السيرفر' : 'كود من السيرفر'),
                            style: T.tiny.copyWith(color: _error == null ? p.t4 : p.bad, fontSize: 11)),
                      ),
                      const SizedBox(height: 10),
                      GhostButton(
                        label: _loading ? 'جارٍ التوليد…' : 'كود جديد',
                        height: 44,
                        expand: true,
                        onTap: _loading ? null : _generate,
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
                Text('أجهزة الفرع', style: T.h1.copyWith(color: p.t1)),
                Text('متصلة ببعض عبر شبكة المطعم المحلية، حتى بدون إنترنت.',
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11.5)),
                const SizedBox(height: 14),
                Expanded(
                  child: lan.devices.isEmpty
                      ? Center(
                          child: Text(
                            lan.config.role == LanRole.hub
                                ? 'لم ينضم أي جهاز بعد.'
                                : 'قائمة الأجهزة تظهر على الجهاز الرئيسي فقط.',
                            style: T.small.copyWith(color: p.t4),
                          ),
                        )
                      : ListView.separated(
                          itemCount: lan.devices.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final device = lan.devices[index];
                            final status = !device.isApproved
                                ? 'بانتظار الموافقة'
                                : device.isOnline
                                    ? 'متصل'
                                    : 'غير متصل';
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: p.card,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: p.w06),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(device.alias,
                                        style: T.small.copyWith(color: p.t1)),
                                  ),
                                  Text(status,
                                      style: T.tiny.copyWith(
                                        color: device.isApproved && device.isOnline ? p.good : p.t4,
                                        fontSize: 11,
                                      )),
                                ],
                              ),
                            );
                          },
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
