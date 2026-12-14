import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/json.dart';
import '../../../core/lan/hub_client.dart';
import '../../../core/lan/hub_server.dart';
import '../../../core/lan/lan_models.dart';
import '../../license/domain/license_models.dart';

class LanState {
  const LanState({
    this.config = const LanConfig(),
    this.devices = const [],
    this.machines = const [],
    this.pendingUploads = 0,
    this.refusedUploads = const [],
    this.found = const [],
    this.hubStatus,
    this.searching = false,
    this.busy = false,
    this.error,
    this.pairCode,
    this.issuingCode = false,
    this.codeError,
  });

  final LanConfig config;
  final List<LanDevice> devices;
  final List<BranchMachine> machines;

  // On the main till: writes taken offline still waiting for TableTrack, and the ones it refused.
  final int pendingUploads;
  final List<Map<String, dynamic>> refusedUploads;
  final List<FoundHub> found;

  // On a branch till: pending, approved, removed or unreachable.
  final String? hubStatus;
  final bool searching;
  final bool busy;
  final String? error;
  final String? pairCode;
  final bool issuingCode;
  final String? codeError;

  // Where this till reaches the main till's local endpoints, while it is the main till or approved by it.
  String? get hubAddress => switch (config.role) {
        LanRole.hub => 'http://127.0.0.1:$hubHttpPort',
        LanRole.client when hubStatus == 'approved' => config.hubAddress,
        _ => null,
      };

  String? get hubToken => config.role == LanRole.client ? config.token : null;

  LanState copyWith({
    LanConfig? config,
    List<LanDevice>? devices,
    List<BranchMachine>? machines,
    int? pendingUploads,
    List<Map<String, dynamic>>? refusedUploads,
    List<FoundHub>? found,
    String? hubStatus,
    bool? searching,
    bool? busy,
    String? error,
    bool clearError = false,
    String? pairCode,
    bool? issuingCode,
    String? codeError,
  }) =>
      LanState(
        config: config ?? this.config,
        devices: devices ?? this.devices,
        machines: machines ?? this.machines,
        pendingUploads: pendingUploads ?? this.pendingUploads,
        refusedUploads: refusedUploads ?? this.refusedUploads,
        found: found ?? this.found,
        hubStatus: hubStatus ?? this.hubStatus,
        searching: searching ?? this.searching,
        busy: busy ?? this.busy,
        error: clearError ? null : (error ?? this.error),
        pairCode: pairCode ?? this.pairCode,
        issuingCode: issuingCode ?? this.issuingCode,
        codeError: codeError,
      );
}

final lanProvider = NotifierProvider<LanController, LanState>(LanController.new);

class LanController extends Notifier<LanState> {
  static const _configKey = 'lan.config';

  late final KvCache _cache = KvCache(ref.read(servicesProvider).db);
  late final HubServer _server = HubServer(_cache, () => _api.workOffline ? '' : _api.baseUrl);
  final _client = HubClient();
  Timer? _heartbeat;
  StreamSubscription<void>? _deviceChanges;

  @override
  LanState build() {
    ref.onDispose(() {
      _heartbeat?.cancel();
      _deviceChanges?.cancel();
      _server.stop();
    });
    if (!kIsWeb) Future.microtask(_restore);
    return const LanState();
  }

  ApiClient get _api => ref.read(servicesProvider).api;

  String get _tillName {
    final session = ref.read(sessionProvider);
    return session.machineAlias ?? session.branchName ?? 'الجهاز الرئيسي';
  }

  Future<void> _restore() async {
    final config = LanConfig.fromJson(asMap(await _cache.read(_configKey)));
    state = state.copyWith(config: config);
    if (config.role == LanRole.hub) await _startHub();
    if (config.role == LanRole.client) _startHeartbeat();
  }

  Future<void> _save(LanConfig config) async {
    await _cache.write(_configKey, config.toJson());
    state = state.copyWith(config: config);
  }

  Future<void> becomeHub() async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      _heartbeat?.cancel();
      await _startHub();
      await _save(const LanConfig(role: LanRole.hub));
    } catch (error) {
      _api.useGateway(null);
      state = state.copyWith(error: 'تعذر تشغيل الجهاز الرئيسي على الشبكة: $error');
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  Future<void> _startHub() async {
    await _server.start(_tillName);
    // The main till sells through its own gateway too, so its orders share one order book.
    _api.useGateway('http://127.0.0.1:$hubHttpPort');
    _deviceChanges ??= _server.changes.listen((_) => _loadDevices());
    await _loadDevices();
  }

  Future<void> _loadDevices() async => state = state.copyWith(
        devices: await _server.devices(),
        pendingUploads: _server.pendingUploads,
        refusedUploads: _server.refusedUploads,
      );

  Future<void> loadMachines() async {
    try {
      final data = await _api.get('/pos/multi-pos/machines');
      state = state.copyWith(machines: [
        for (final row in data is List ? data : const []) BranchMachine.fromJson(asMap(row)),
      ]);
    } on ApiException {
      // An older server or no internet leaves the map to the local network alone.
    }
  }

  Future<void> issueCode() async {
    state = state.copyWith(issuingCode: true);
    try {
      final code = asString(asMap(await _api.post('/pos/multi-pos/activation-codes'))['code']) ?? '';
      state = state.copyWith(
        pairCode: code.length == 8 ? '${code.substring(0, 4)}-${code.substring(4)}' : code,
        issuingCode: false,
      );
    } on ApiException catch (error) {
      state = state.copyWith(
        issuingCode: false,
        codeError: error.statusCode == 403
            ? 'حسابك لا يملك صلاحية إضافة الأجهزة. سجّل الدخول بحساب المدير أو أنشئ الكود من لوحة التحكم.'
            : cashierMessage(error),
      );
    }
  }

  Future<void> search() async {
    state = state.copyWith(searching: true, found: const [], clearError: true);
    try {
      final found = await _client.find();
      state = state.copyWith(
        found: found,
        error: found.isEmpty ? 'لم يتم العثور على جهاز رئيسي على نفس الشبكة.' : null,
      );
    } finally {
      state = state.copyWith(searching: false);
    }
  }

  Future<void> join(FoundHub hub) async {
    state = state.copyWith(busy: true, clearError: true);
    try {
      final session = ref.read(sessionProvider);
      final services = ref.read(servicesProvider);
      final reply = await _client.join(
        hub.address,
        deviceId: services.deviceId,
        alias: session.machineAlias ?? services.deviceId,
      );
      await _server.stop();
      _api.useGateway(null);
      await _save(LanConfig(
        role: LanRole.client,
        hubAddress: hub.address,
        hubName: reply.name,
        token: reply.token,
      ));
      state = state.copyWith(hubStatus: reply.status);
      _startHeartbeat();
    } catch (error) {
      state = state.copyWith(error: 'تعذر الاتصال بالجهاز الرئيسي.');
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  void _startHeartbeat() {
    _heartbeat?.cancel();
    _checkHub();
    _heartbeat = Timer.periodic(const Duration(seconds: 15), (_) => _checkHub());
  }

  Future<void> _checkHub() async {
    final config = state.config;
    if (config.hubAddress == null || config.token == null) return;
    final status = await _client.status(config.hubAddress!, config.token!);
    // Only an approved till goes through the main till; otherwise it talks to TableTrack itself.
    _api.useGateway(status == 'approved' ? config.hubAddress : null, token: config.token);
    state = state.copyWith(hubStatus: status);
  }

  Future<void> leave() async {
    _heartbeat?.cancel();
    await _server.stop();
    _api.useGateway(null);
    await _save(const LanConfig());
    state = state.copyWith(devices: const [], found: const [], hubStatus: '');
  }

  Future<void> approve(String deviceId) async {
    final limit = LicenseSnapshot.fromJson(asMap(await _cache.read('license'))).machinesLimit;
    final approved = state.devices.where((device) => device.isApproved && !device.isPhone).length;
    final phone = state.devices.any((device) => device.deviceId == deviceId && device.isPhone);
    // The main till is a device of the plan too; the calls phone is not.
    if (!phone && limit != null && approved + 1 >= limit) {
      state = state.copyWith(error: 'وصلت لحد الأجهزة في الباقة ($limit). جدّد الباقة أو احذف جهازًا.');
      return;
    }
    final access = phone ? await _issueCallKey(deviceId) : null;
    await _setStatus(deviceId, 'approved', callAccess: access);
    if (phone && access == null) {
      state = state.copyWith(error: 'تمت الموافقة على الموبايل على شبكة المطعم فقط، وتعذّر ربطه بالسيرفر. احذفه واربطه من جديد حين يتوفر الإنترنت.');
    }
  }

  Future<void> remove(String deviceId) async {
    final phone = state.devices.where((device) => device.deviceId == deviceId && device.callPhoneId != null).firstOrNull;
    if (phone != null) {
      try {
        await _api.delete('/pos/call-phones/${phone.callPhoneId}');
      } on ApiException catch (error) {
        // A key the server already dropped is gone either way; anything else must not leave a live key behind.
        if (error.statusCode != 404) {
          state = state.copyWith(error: 'تعذّر إلغاء مفتاح الموبايل على السيرفر. حاول مرة أخرى.');
          return;
        }
      }
    }
    await _setStatus(deviceId, 'removed', clearCallAccess: true);
  }

  Future<({int id, String key})?> _issueCallKey(String deviceId) async {
    final device = state.devices.where((device) => device.deviceId == deviceId).firstOrNull;
    if (device?.callKey != null) return (id: device!.callPhoneId!, key: device.callKey!);
    try {
      final data = asMap(await _api.post('/pos/call-phones', body: {'name': device?.alias ?? deviceId}));
      final id = asInt(asMap(data['phone'])['id']);
      final key = asString(data['key']);
      return id == null || key == null ? null : (id: id, key: key);
    } on ApiException {
      return null;
    }
  }

  Future<void> _setStatus(
    String deviceId,
    String status, {
    ({int id, String key})? callAccess,
    bool clearCallAccess = false,
  }) async {
    final list = [
      for (final device in await _server.devices())
        device.deviceId == deviceId
            ? device.copyWith(status: status, callAccess: callAccess, clearCallAccess: clearCallAccess)
            : device,
    ];
    await _server.saveDevices(list);
    state = state.copyWith(clearError: true);
  }
}

// SUMMARY
// Local network controller: restores this till's role on start, runs the main till's server
// and gateway or a branch till's 15-second heartbeat, points the API at the main till while
// approved, finds and joins a main till, lets the main till approve tills within the plan's
// device limit or remove them, gives an approved restaurant phone its server key for calls over
// mobile data and revokes it when the phone is removed, reports the writes waiting for upload or refused, lists the
// branch's activated tills and issues activation codes for new ones.
