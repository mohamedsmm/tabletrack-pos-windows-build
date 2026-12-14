import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

const _channel = MethodChannel('icodet/calls');
const _brand = Color(0xFF087E8B);

void main() => runApp(const CallsApp());

class CallsApp extends StatelessWidget {
  const CallsApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'iCodet المكالمات',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: _brand, useMaterial3: true),
        builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const PairScreen(),
      );
}

class PairScreen extends StatefulWidget {
  const PairScreen({super.key});

  @override
  State<PairScreen> createState() => _PairScreenState();
}

class _PairScreenState extends State<PairScreen> {
  final _alias = TextEditingController(text: 'موبايل المكالمات');
  String? _hubName;
  String _status = 'none';
  bool _permitted = false;
  bool _busy = false;
  List<({String address, String name})> _found = const [];
  String? _message;
  Timer? _waiting;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _waiting?.cancel();
    _alias.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final state = Map<String, dynamic>.from(await _channel.invokeMethod<Map>('state') ?? const {});
    _hubName = state['hub_name'] as String?;
    _permitted = state['permitted'] == true;
    if (state['token'] == null) {
      setState(() => _status = 'none');
      return;
    }
    await _checkStatus();
  }

  Future<void> _checkStatus() async {
    final status = await _channel.invokeMethod<String>('status') ?? 'unreachable';
    if (!mounted) return;
    setState(() => _status = status);
    _waiting?.cancel();
    // Waiting for the manager: asked again until the main till answers.
    if (status == 'pending') _waiting = Timer(const Duration(seconds: 3), _checkStatus);
    if (status == 'approved') await _start();
  }

  Future<void> _start() async {
    final permitted = await _channel.invokeMethod<bool>('permit') ?? false;
    if (!mounted) return;
    setState(() => _permitted = permitted);
    if (permitted) await _channel.invokeMethod<void>('start');
  }

  Future<void> _find() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final rows = await _channel.invokeMethod<List>('find') ?? const [];
      _found = [
        for (final row in rows.cast<String>()) (address: row.split('|').first, name: row.split('|').skip(1).join('|')),
      ];
      if (_found.isEmpty) _message = 'لم يتم العثور على الجهاز الرئيسي. تأكد أن الموبايل على نفس شبكة الواي فاي.';
    } on PlatformException catch (error) {
      _message = 'تعذر البحث: ${error.message}';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _join(({String address, String name}) hub) async {
    setState(() => _busy = true);
    try {
      await _channel.invokeMethod<String>('join', {'hub': hub.address, 'alias': _alias.text.trim()});
      _hubName = hub.name;
      _found = const [];
      await _checkStatus();
    } on PlatformException catch (error) {
      _message = 'تعذر الاتصال بالجهاز الرئيسي: ${error.message}';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forget() async {
    _waiting?.cancel();
    await _channel.invokeMethod<void>('forget');
    setState(() {
      _status = 'none';
      _hubName = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('iCodet المكالمات')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'يعرض رقم المتصل على شاشات الكاشير في المطعم عند ورود مكالمة على هذا الموبايل.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          if (_status == 'none' || _status == 'removed') ..._pairing(theme) else ..._paired(theme),
          if (_message != null) ...[
            const SizedBox(height: 16),
            Text(_message!, style: TextStyle(color: theme.colorScheme.error)),
          ],
        ],
      ),
    );
  }

  List<Widget> _pairing(ThemeData theme) => [
        if (_status == 'removed')
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text('تم حذف هذا الموبايل من الجهاز الرئيسي. اربطه من جديد.'),
          ),
        TextField(controller: _alias, decoration: const InputDecoration(labelText: 'اسم الموبايل', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _busy ? null : _find,
          icon: const Icon(Icons.wifi_find),
          label: Text(_busy ? 'جارٍ البحث…' : 'البحث عن الجهاز الرئيسي'),
        ),
        for (final hub in _found)
          Card(
            child: ListTile(
              leading: const Icon(Icons.point_of_sale),
              title: Text(hub.name),
              subtitle: Text(hub.address, textDirection: TextDirection.ltr),
              trailing: const Text('ربط'),
              onTap: _busy ? null : () => _join(hub),
            ),
          ),
      ];

  List<Widget> _paired(ThemeData theme) {
    final (icon, color, text) = switch (_status) {
      'approved' when _permitted => (Icons.check_circle, Colors.green, 'يعمل. أي مكالمة واردة تظهر على الكاشير.'),
      'approved' => (Icons.warning_amber, Colors.orange, 'اسمح للتطبيق بقراءة حالة الهاتف وسجل المكالمات ليعرض الرقم.'),
      'pending' => (Icons.hourglass_top, Colors.orange, 'بانتظار موافقة المدير من الجهاز الرئيسي (الأجهزة ← الموافقة).'),
      _ => (Icons.wifi_off, Colors.red, 'الجهاز الرئيسي غير متاح. تأكد أنه يعمل وعلى نفس الشبكة.'),
    };
    return [
      Card(
        child: ListTile(
          leading: Icon(icon, color: color, size: 32),
          title: Text(_hubName ?? 'الجهاز الرئيسي'),
          subtitle: Text(text),
        ),
      ),
      const SizedBox(height: 12),
      if (_status == 'approved' && !_permitted) FilledButton(onPressed: _start, child: const Text('السماح')),
      if (_status == 'unreachable') FilledButton(onPressed: _checkStatus, child: const Text('إعادة المحاولة')),
      const SizedBox(height: 8),
      OutlinedButton(onPressed: _forget, child: const Text('إلغاء الربط')),
    ];
  }
}

// SUMMARY
// The phone app's only screen: finds the main till on the Wi-Fi, pairs this phone with it,
// waits for the manager's approval, asks for the call permissions and starts the service that
// sends each incoming number to the cashiers.
