import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/lan/lan_models.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../lan/controllers/lan_controller.dart';

class DevicesScreen extends ConsumerStatefulWidget {
  const DevicesScreen({super.key});

  @override
  ConsumerState<DevicesScreen> createState() => _DevicesScreenState();
}

class _Node {
  const _Node({
    required this.id,
    required this.name,
    required this.kind,
    required this.status,
    required this.tone,
    required this.linked,
    this.isHub = false,
    this.role = 'جهاز فرعي',
    this.address,
    this.lastSeen,
    this.device,
  });

  final String id;
  final String name;
  final String kind;
  final String status;
  final PillTone tone;
  final bool linked;
  final bool isHub;
  final String role;
  final String? address;
  final DateTime? lastSeen;

  // Set only for a till the main till knows on the network, so it can be approved or removed.
  final LanDevice? device;
}

class _DevicesScreenState extends ConsumerState<DevicesScreen> {
  String? _selected;
  Timer? _refresh;

  @override
  void initState() {
    super.initState();
    Future.microtask(_reload);
    // Online state comes from the last contact time, so the map has to be redrawn.
    _refresh = Timer.periodic(const Duration(seconds: 30), (_) => _reload());
  }

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }

  Future<void> _reload() async {
    await ref.read(lanProvider.notifier).loadMachines();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final session = ref.watch(sessionProvider);
    final services = ref.watch(servicesProvider);
    final online = ref.watch(connectivityProvider);
    final lan = ref.watch(lanProvider);
    final controller = ref.read(lanProvider.notifier);

    final self = _Node(
      id: 'self',
      name: session.machineAlias ?? 'هذا الجهاز',
      kind: 'كاشير · هذا الجهاز',
      status: online ? 'متصل' : 'بدون إنترنت',
      tone: online ? PillTone.good : PillTone.warn,
      linked: online,
      role: 'منفرد',
      lastSeen: DateTime.now(),
    );
    final known = {for (final device in lan.devices) device.deviceId};
    // The name the till was activated with on the server, which the dashboard shows too.
    final serverNames = {
      for (final machine in lan.machines)
        if (machine.alias.trim().isNotEmpty) machine.deviceId: machine.alias.trim(),
    };
    final activated = [
      for (final machine in lan.machines)
        if (machine.deviceId != services.deviceId && !known.contains(machine.deviceId))
          _Node(
            id: 'machine:${machine.deviceId}',
            name: machine.alias,
            kind: 'كاشير مفعّل على السيرفر',
            status: 'لم ينضم للشبكة',
            tone: PillTone.neutral,
            linked: false,
            lastSeen: machine.lastSeen,
          ),
    ];

    final (_Node center, List<_Node> others) = switch (lan.config.role) {
      LanRole.hub => (
          _Node(
            id: 'self',
            name: self.name,
            kind: 'كاشير · هذا الجهاز · الجهاز الرئيسي',
            status: self.status,
            tone: self.tone,
            linked: online,
            isHub: true,
            role: 'الجهاز الرئيسي',
            lastSeen: self.lastSeen,
          ),
          [
            for (final device in lan.devices.where((device) => device.status != 'removed'))
              _Node(
                id: 'lan:${device.deviceId}',
                name: serverNames[device.deviceId] ?? device.alias,
                kind: device.isPhone
                    ? 'موبايل المكالمات · يعرض رقم المتصل'
                    : 'كاشير على شبكة المطعم${device.address == null ? '' : ' · ${device.address}'}',
                status: !device.isApproved
                    ? 'بانتظار الموافقة'
                    : device.isOnline
                        ? 'متصل'
                        : 'غير متصل',
                tone: !device.isApproved
                    ? PillTone.warn
                    : device.isOnline
                        ? PillTone.good
                        : PillTone.neutral,
                linked: device.isApproved && device.isOnline,
                address: device.address,
                lastSeen: device.lastSeen,
                device: device,
              ),
            ...activated,
          ],
        ),
      LanRole.client => (
          _Node(
            id: 'hub',
            name: lan.config.hubName ?? 'الجهاز الرئيسي',
            kind: 'الجهاز الرئيسي',
            status: lan.hubStatus == 'unreachable' ? 'متوقف' : 'متصل',
            tone: lan.hubStatus == 'unreachable' ? PillTone.bad : PillTone.good,
            linked: online,
            isHub: true,
            role: 'الجهاز الرئيسي',
            address: lan.config.hubAddress,
          ),
          [
            _Node(
              id: 'self',
              name: self.name,
              kind: self.kind,
              status: switch (lan.hubStatus) {
                'approved' => 'متصل',
                'pending' => 'بانتظار الموافقة',
                'removed' => 'محذوف من الشبكة',
                'unreachable' => 'يعمل منفردًا',
                _ => 'جارٍ التحقق…',
              },
              tone: switch (lan.hubStatus) {
                'approved' => PillTone.good,
                'removed' => PillTone.bad,
                _ => PillTone.warn,
              },
              linked: lan.hubStatus == 'approved',
              lastSeen: self.lastSeen,
            ),
          ],
        ),
      LanRole.none => (self, activated),
    };

    final nodes = [center, ...others];
    final selected = nodes.firstWhere((node) => node.id == _selected, orElse: () => center);

    return Row(
      children: [
        Expanded(
          child: Panel(
            padding: EdgeInsets.zero,
            clip: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(p, lan, controller),
                for (final banner in _banners(lan, online))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(26, 0, 26, 8),
                    child: _Banner(text: banner.$1, tone: banner.$2),
                  ),
                if (lan.config.role == LanRole.none)
                  for (final hub in lan.found)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(26, 0, 26, 8),
                      child: CardBox(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text('${hub.name} · ${hub.address}',
                                  style: T.small.copyWith(color: p.t1)),
                            ),
                            SoftButton(
                              label: 'اتصال',
                              height: 36,
                              onTap: lan.busy ? null : () => controller.join(hub),
                            ),
                          ],
                        ),
                      ),
                    ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(26, 4, 26, 26),
                    child: _NetworkMap(
                      server: _Node(
                        id: 'server',
                        name: 'السيرفر',
                        kind: '',
                        status: online ? (Uri.tryParse(services.api.baseUrl)?.host ?? '') : 'لا يوجد إنترنت',
                        tone: online ? PillTone.neutral : PillTone.warn,
                        linked: online,
                      ),
                      center: center,
                      others: others,
                      selectedId: selected.id,
                      onPick: (node) => setState(() => _selected = node.id),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 400,
          child: Panel(
            padding: const EdgeInsets.all(22),
            child: _Details(
              node: selected,
              pendingUploads: selected.isHub && lan.config.role == LanRole.hub ? lan.pendingUploads : null,
              refusedUploads: selected.isHub && lan.config.role == LanRole.hub ? lan.refusedUploads : const [],
              lan: lan,
              onApprove: (device) => controller.approve(device.deviceId),
              onRemove: (device) {
                controller.remove(device.deviceId);
                setState(() => _selected = null);
              },
              onIssueCode: controller.issueCode,
            ),
          ),
        ),
      ],
    );
  }

  Widget _header(Palette p, LanState lan, LanController controller) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(26, 22, 26, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('أجهزة الفرع', style: T.h1.copyWith(color: p.t1, fontSize: 24)),
                const SizedBox(height: 2),
                Text('متصلة ببعض عبر شبكة المطعم المحلية، حتى بدون إنترنت',
                    style: T.small.copyWith(color: p.t4, fontSize: 13)),
              ],
            ),
          ),
          ...switch (lan.config.role) {
            LanRole.none => [
                GhostButton(
                  label: lan.searching ? 'جارٍ البحث…' : 'البحث عن الجهاز الرئيسي',
                  height: 42,
                  onTap: lan.searching ? null : controller.search,
                ),
                const SizedBox(width: 8),
                PrimaryButton(
                  label: 'اجعل هذا الجهاز الرئيسي',
                  height: 42,
                  enabled: !lan.busy,
                  onTap: controller.becomeHub,
                ),
              ],
            LanRole.hub => [
                GhostButton(label: 'إيقاف الجهاز الرئيسي', height: 42, onTap: controller.leave),
              ],
            LanRole.client => [
                GhostButton(label: 'قطع الاتصال بالجهاز الرئيسي', height: 42, onTap: controller.leave),
              ],
          },
        ],
      ),
    );
  }

  List<(String, PillTone)> _banners(LanState lan, bool online) => [
        if (lan.error != null) (lan.error!, PillTone.bad),
        if (lan.config.role == LanRole.client && lan.hubStatus == 'unreachable')
          ('الجهاز الرئيسي متوقف أو غير موجود على الشبكة. هذا الجهاز يكمل البيع منفردًا ويتصل بالسيرفر مباشرة.',
              PillTone.bad),
        if (!online && lan.config.role == LanRole.hub)
          ('لا يوجد إنترنت. الأجهزة ما زالت متصلة ببعض عبر شبكة المطعم، والطلبات محفوظة على الجهاز الرئيسي · '
              '${lan.pendingUploads} بانتظار الرفع.', PillTone.warn),
        if (!online && lan.config.role != LanRole.hub)
          ('لا يوجد إنترنت. الطلبات محفوظة على هذا الجهاز وتُرفع تلقائيًا عند عودة الاتصال.', PillTone.warn),
      ];
}

Color _ink(Palette p, PillTone tone) => switch (tone) {
      PillTone.good => p.good,
      PillTone.bad => p.bad,
      PillTone.warn => const Color(0xFFB45309),
      PillTone.info => const Color(0xFF2563EB),
      PillTone.accent => Palette.accent,
      PillTone.neutral => p.t4,
    };

class _Banner extends StatelessWidget {
  const _Banner({required this.text, required this.tone});

  final String text;
  final PillTone tone;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final ink = _ink(p, tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: ink.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(text, style: T.small.copyWith(color: ink, height: 1.7, fontSize: 13.5)),
    );
  }
}

class _NetworkMap extends StatelessWidget {
  const _NetworkMap({
    required this.server,
    required this.center,
    required this.others,
    required this.selectedId,
    required this.onPick,
  });

  final _Node server;
  final _Node center;
  final List<_Node> others;
  final String selectedId;
  final ValueChanged<_Node> onPick;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.sunken,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: p.w06),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth;
          final height = box.maxHeight;
          final serverAt = Offset(width / 2, height * 0.12);
          final centerAt = Offset(width / 2, height * 0.47);
          final spots = [
            for (var i = 0; i < others.length; i++)
              Offset(width * (i + 1) / (others.length + 1), height * 0.84),
          ];
          final nodeWidth = math.min(196.0, width / math.max(others.length, 1) - 16);
          final upstreamOk = server.linked && center.linked;
          final links = [
            (serverAt, centerAt, upstreamOk ? p.good : p.w25, upstreamOk),
            for (var i = 0; i < others.length; i++)
              (centerAt, spots[i], others[i].linked ? p.good : p.w25, others[i].linked),
          ];

          Widget place(_Node node, Offset at, {bool pickable = true}) => Positioned(
                left: at.dx - nodeWidth / 2,
                top: at.dy - 32,
                width: nodeWidth,
                child: _NodeCard(
                  node: node,
                  selected: node.id == selectedId,
                  icon: node.id == 'server' ? Icons.cloud_outlined : Icons.point_of_sale_outlined,
                  onTap: pickable ? () => onPick(node) : null,
                ),
              );

          return Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _GridPainter(p.w10))),
              Positioned.fill(child: CustomPaint(painter: _LinksPainter(links))),
              place(server, serverAt, pickable: false),
              place(center, centerAt),
              for (var i = 0; i < others.length; i++) place(others[i], spots[i]),
              if (others.isEmpty)
                Positioned(
                  left: 0,
                  right: 0,
                  top: height * 0.78,
                  child: Text(
                    'لا توجد أجهزة أخرى بعد. أضف جهازًا بالكود من اللوحة الجانبية.',
                    textAlign: TextAlign.center,
                    style: T.small.copyWith(color: p.t5),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _NodeCard extends StatelessWidget {
  const _NodeCard({required this.node, required this.selected, required this.icon, this.onTap});

  final _Node node;
  final bool selected;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final ink = _ink(p, node.tone);
    final isServer = node.id == 'server';
    final (boxColor, iconColor) = node.isHub
        ? (Palette.accent, Palette.onAccent)
        : isServer
            ? (const Color(0xFF3B82F6).withValues(alpha: 0.14), const Color(0xFF2563EB))
            : node.tone == PillTone.good
                ? (p.w06, p.t3)
                : (ink.withValues(alpha: 0.14), ink);
    return Tappable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: p.panel,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? Palette.accent : p.w10, width: 1.5),
        ),
        child: Opacity(
          opacity: node.tone == PillTone.neutral && !isServer ? 0.7 : 1,
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: boxColor, borderRadius: BorderRadius.circular(13)),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(node.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: T.label.copyWith(color: p.t1, fontSize: 13.5, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(node.isHub ? 'الجهاز الرئيسي · ${node.status}' : node.status,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: T.tiny.copyWith(color: ink, fontSize: 11.5)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  _GridPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final dot = Paint()..color = color;
    for (double x = 11; x < size.width; x += 22) {
      for (double y = 11; y < size.height; y += 22) {
        canvas.drawCircle(Offset(x, y), 1, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.color != color;
}

class _LinksPainter extends CustomPainter {
  _LinksPainter(this.links);

  final List<(Offset, Offset, Color, bool)> links;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (from, to, color, solid) in links) {
      final paint = Paint()
        ..color = color
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      if (solid) {
        canvas.drawLine(from, to, paint);
        continue;
      }
      final length = (to - from).distance;
      final step = (to - from) / length;
      for (double run = 0; run < length; run += 13) {
        canvas.drawLine(from + step * run, from + step * math.min(run + 6, length), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_LinksPainter old) => true;
}

class _Details extends StatelessWidget {
  const _Details({
    required this.node,
    required this.pendingUploads,
    required this.refusedUploads,
    required this.lan,
    required this.onApprove,
    required this.onRemove,
    required this.onIssueCode,
  });

  final _Node node;
  final int? pendingUploads;
  final List<Map<String, dynamic>> refusedUploads;
  final LanState lan;
  final ValueChanged<LanDevice> onApprove;
  final ValueChanged<LanDevice> onRemove;
  final VoidCallback onIssueCode;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final device = node.device;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(node.name, style: T.h2.copyWith(color: p.t1, fontSize: 22)),
                        const SizedBox(height: 4),
                        Text(node.kind, style: T.small.copyWith(color: p.t4, fontSize: 13)),
                      ],
                    ),
                  ),
                  StatusPill(label: node.status, tone: node.tone, dot: true),
                ],
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 2.6,
                children: [
                  _Fact(label: 'عنوان الشبكة', value: node.address ?? '—'),
                  _Fact(label: 'دوره', value: node.role),
                  _Fact(label: 'آخر اتصال', value: _seen(node.lastSeen)),
                  _Fact(label: 'بانتظار الرفع', value: pendingUploads?.toString() ?? '—'),
                ],
              ),
              const SizedBox(height: 16),
              if (device != null && !device.isApproved) ...[
                PrimaryButton(
                  label: 'الموافقة على الجهاز',
                  height: 52,
                  expand: true,
                  onTap: () => onApprove(device),
                ),
                const SizedBox(height: 8),
              ],
              if (node.isHub)
                CardBox(
                  color: p.card,
                  border: false,
                  child: Text(
                    'الجهاز الرئيسي يجمع طلبات كل الأجهزة ويرسل التذاكر لشاشات المطبخ، وهو المسؤول عن الرفع للسيرفر. يُفضَّل أن يكون جهازًا ثابتًا لا يُغلق.',
                    style: T.small.copyWith(color: p.t3, height: 1.7, fontSize: 13.5),
                  ),
                ),
              if (node.id.startsWith('machine:'))
                Text(
                  'هذا الجهاز مفعّل على السيرفر لكنه لم ينضم لشبكة المطعم. على الجهاز نفسه افتح «أجهزة الفرع» واضغط «البحث عن الجهاز الرئيسي».',
                  style: T.small.copyWith(color: p.t4, height: 1.7, fontSize: 13),
                ),
              for (final refused in refusedUploads)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'رفض السيرفر: ${refused['method']} ${refused['path']} — ${refused['message']}',
                    style: T.tiny.copyWith(color: p.bad),
                  ),
                ),
              if (device != null)
                Tappable(
                  onTap: () => onRemove(device),
                  child: SizedBox(
                    height: 48,
                    child: Center(
                      child: Text('فصل الجهاز عن الفرع', style: T.small.copyWith(color: p.bad, fontSize: 14)),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        _AddDevice(lan: lan, onIssueCode: onIssueCode),
      ],
    );
  }

  String _seen(DateTime? at) {
    if (at == null) return '—';
    final ago = DateTime.now().difference(at);
    if (ago.inMinutes < 1) return 'الآن';
    if (ago.inMinutes < 60) return 'منذ ${ago.inMinutes} د';
    final time = '${at.hour.toString().padLeft(2, '0')}:${at.minute.toString().padLeft(2, '0')}';
    if (ago.inHours < 24) return time;
    return '${at.year}-${at.month.toString().padLeft(2, '0')}-${at.day.toString().padLeft(2, '0')}';
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: p.w04, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: T.tiny.copyWith(color: p.t4, fontSize: 11.5)),
          const SizedBox(height: 2),
          Text(value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: T.label.copyWith(color: p.t1, fontSize: 14.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _AddDevice extends StatelessWidget {
  const _AddDevice({required this.lan, required this.onIssueCode});

  final LanState lan;
  final VoidCallback onIssueCode;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final code = lan.pairCode;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.w14),
      ),
      child: Column(
        children: [
          Text('إضافة جهاز جديد', style: T.h3.copyWith(color: p.t1, fontSize: 15)),
          const SizedBox(height: 6),
          Text(
            'على الجهاز الجديد ثبّت البرنامج واكتب الكود في شاشة «ربط الجهاز بالفرع». يجب أن يكون على نفس شبكة المطعم.',
            textAlign: TextAlign.center,
            style: T.small.copyWith(color: p.t4, height: 1.7, fontSize: 13),
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Num(
              code ?? '— — — —',
              key: ValueKey(code),
              style: T.moneyBig.copyWith(fontSize: 32, letterSpacing: 6, color: code == null ? p.t5 : p.t1),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            lan.codeError ?? (code == null ? 'اضغط «كود جديد» لإنشاء كود من السيرفر' : 'صالح لمدة 60 دقيقة ولجهاز واحد'),
            textAlign: TextAlign.center,
            style: T.tiny.copyWith(color: lan.codeError == null ? p.t5 : p.bad, fontSize: 12, height: 1.6),
          ),
          const SizedBox(height: 12),
          GhostButton(
            label: lan.issuingCode ? 'جارٍ الإنشاء…' : 'كود جديد',
            height: 42,
            expand: true,
            onTap: lan.issuingCode ? null : onIssueCode,
          ),
        ],
      ),
    );
  }
}

// SUMMARY
// Branch devices page drawn as a network map: the server, the main till and the other tills with
// their links and state. The side panel shows the picked till's address, role, last contact and
// pending uploads, approves or removes tills on the local network, and issues activation codes.
