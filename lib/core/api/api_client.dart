import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../diag/trace.dart';
import '../lan/lan_models.dart';
import 'api_exception.dart';

/// One HTTP entry point for the whole app. Screens never touch it: controllers
/// call repositories, repositories call this.
///
/// Two credentials travel in different places and must not be mixed up:
///  * the user token goes in the `Authorization: Bearer` header;
///  * the machine token goes in the body or query as `pos_machine_token`.
const accountLockCodes = {'account_suspended', 'plan_expired'};

class ApiClient {
  ApiClient({Dio? dio, String? baseUrl})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              connectTimeout: AppConfig.connectTimeout,
              receiveTimeout: AppConfig.receiveTimeout,
              headers: {'Accept': 'application/json'},
            ),
          ) {
    this.baseUrl = baseUrl ?? AppConfig.defaultBaseUrl;
  }

  final Dio _dio;
  String _baseUrl = AppConfig.defaultBaseUrl;

  String? userToken;
  String? machineToken;

  // Set by the device's "work without internet" switch; the main till on the LAN still answers.
  bool workOffline = false;

  void _refuseWhenOffline() {
    if (workOffline && _gateway == null) {
      throw ApiException(failure: ApiFailure.offline, message: 'العمل بدون إنترنت مفعّل على هذا الجهاز.');
    }
  }

  /// Called when the server answers 401 so the app can drop to the lock screen.
  void Function()? onUnauthorized;

  // Called when the server refuses the restaurant itself: suspended, or no plan that includes POS.
  void Function()? onAccountLocked;

  String get baseUrl => _baseUrl;

  String? _gateway;

  /// Sends every call through the main till at [hubUrl] instead of straight
  /// to TableTrack; null goes direct again.
  void useGateway(String? hubUrl, {String? token}) {
    _gateway = hubUrl == null ? null : '$hubUrl${AppConfig.apiSuffix}';
    _dio.options.baseUrl = _gateway ?? _baseUrl;
    if (token == null) {
      _dio.options.headers.remove('x-hub-token');
    } else {
      _dio.options.headers['x-hub-token'] = token;
    }
  }

  /// Accepts `https://host`, `https://host/`, or the full API prefix.
  set baseUrl(String value) {
    var url = AppConfig.normalizeServerUrl(value).url;
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    if (url.isEmpty) url = AppConfig.defaultBaseUrl;
    if (!url.endsWith(AppConfig.apiSuffix)) {
      url = '$url${AppConfig.apiSuffix}';
    }
    _baseUrl = url;
    _dio.options.baseUrl = _gateway ?? url;
  }

  /// The host the merchant typed, without the API prefix. Shown in Settings.
  String get displayHost {
    const suffix = AppConfig.apiSuffix;
    if (_baseUrl.endsWith(suffix)) {
      return _baseUrl.substring(0, _baseUrl.length - suffix.length);
    }
    return _baseUrl;
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    bool withUser = true,
    bool withMachine = false,
    Map<String, String>? headers,
    /// Keep the whole body instead of unwrapping `data`: list routes carry
    /// their pagination count next to the rows, not inside them.
    bool raw = false,
    /// Optional bootstrap calls must not sign the cashier out when they fail.
    bool signOutOn401 = true,
  }) => _send(
    'GET',
    path,
    query: query,
    withUser: withUser,
    withMachine: withMachine,
    extraHeaders: headers,
    raw: raw,
    signOutOn401: signOutOn401,
  );

  /// [asUser] sends the call with another staff member's token, so work taken
  /// offline is recorded under the cashier who did it.
  Future<dynamic> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool withUser = true,
    bool withMachine = false,
    String? asUser,
  }) => _send(
    'POST',
    path,
    body: body,
    query: query,
    withUser: withUser,
    withMachine: withMachine,
    asUser: asUser,
  );

  /// Multipart uploads (menu photos). The field name is the caller's: the menu
  /// routes take the picture in `image`.
  Future<dynamic> postForm(
    String path, {
    required FormData form,
    String method = 'POST',
  }) async {
    final headers = <String, String>{};
    if (userToken != null) headers['Authorization'] = 'Bearer $userToken';
    _refuseWhenOffline();
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: form,
        options: Options(method: method, headers: headers),
      );
      return unwrap(response.data);
    } on DioException catch (error) {
      throw _mapError(error);
    }
  }

  Future<dynamic> put(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool withUser = true,
  }) => _send('PUT', path, body: body, query: query, withUser: withUser);

  Future<dynamic> delete(
    String path, {
    bool withUser = true,
    bool withMachine = false,
  }) => _send('DELETE', path, withUser: withUser, withMachine: withMachine);

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    bool withUser = true,
    bool withMachine = false,
    bool raw = false,
    bool signOutOn401 = true,
    String? asUser,
    Map<String, String>? extraHeaders,
  }) async {
    final headers = <String, String>{...?extraHeaders};
    final bearer = asUser ?? userToken;
    if (withUser && bearer != null) {
      headers['Authorization'] = 'Bearer $bearer';
    }
    final params = <String, dynamic>{...?query};
    if (withMachine && machineToken != null) {
      params['pos_machine_token'] = machineToken;
    }
    Object? data = body;
    if (body is Map<String, dynamic> && withMachine && machineToken != null) {
      data = {...body, 'pos_machine_token': machineToken};
    }

    _refuseWhenOffline();
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: data,
        queryParameters: params.isEmpty ? null : params,
        options: Options(method: method, headers: headers),
      );
      return raw ? response.data : unwrap(response.data);
    } on DioException catch (error) {
      final reply = error.response?.data;
      // The server's own reason, not dio's generic paragraph, is what explains a refusal later.
      final reason = reply is Map ? reply['message'] ?? reply['error'] : null;
      trace('$method $path failed: ${error.type.name} ${error.response?.statusCode ?? ''} ${reason ?? ''}'
          '${error.response?.realUri.path == null || error.response!.realUri.path.endsWith(path) ? '' : ' at ${error.response!.realUri.path}'}'
          '${error.response?.redirects.isNotEmpty ?? false ? ' after redirect' : ''}');
      throw _mapError(error, signOutOn401: signOutOn401);
    }
  }

  /// The reply shape is not uniform: most routes answer `{success, message, data}`
  /// while `/auth/login` and `/auth/pin-login` answer `{status, message, data}`.
  /// This is the single place that knows both.
  static dynamic unwrap(dynamic payload) {
    if (payload is! Map) return payload;
    final map = Map<String, dynamic>.from(payload);

    final ok = map['success'] ?? map['status'];
    final message = (map['message'] ?? map['error'] ?? '').toString();
    final failed = ok == false || ok == 'false' || ok == 0;

    if (failed) {
      final code = map['code']?.toString();
      throw ApiException(
        failure: code == 'manager_approval_required'
            ? ApiFailure.managerApprovalRequired
            : ApiFailure.validation,
        message: message.isEmpty ? 'تعذّر تنفيذ الطلب.' : message,
        code: code,
      );
    }

    if (map.containsKey('data')) return map['data'];
    return map;
  }

  ApiException _mapError(DioException error, {bool signOutOn401 = true}) {
    final response = error.response;
    // The main till answered, but it cannot reach TableTrack either.
    if (response == null || response.headers.value(hubOfflineHeader) != null) {
      return ApiException(
        failure: ApiFailure.offline,
        message: 'لا يوجد اتصال بالسيرفر.',
      );
    }
    final status = response.statusCode ?? 0;
    var message = '';
    String? code;
    final data = response.data;
    final details = data is Map ? Map<String, dynamic>.from(data as Map) : null;
    if (data is Map) {
      message = (data['message'] ?? data['error'] ?? '').toString();
      code = data['code']?.toString();
      final errors = data['errors'];
      if (message.isEmpty && errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) message = first.first.toString();
      }
    }
    if (message.isEmpty) message = 'خطأ ($status)';

    if (status == 401) {
      if (signOutOn401) onUnauthorized?.call();
      return ApiException(
        failure: ApiFailure.unauthorized,
        message: message,
        statusCode: status,
        code: code,
        details: details,
      );
    }
    if (status == 403) {
      if (accountLockCodes.contains(code)) onAccountLocked?.call();
      return ApiException(
        failure: code == 'manager_approval_required'
            ? ApiFailure.managerApprovalRequired
            : ApiFailure.forbidden,
        message: message,
        statusCode: status,
        code: code,
        details: details,
      );
    }
    if (status == 409) {
      return ApiException(
        failure: ApiFailure.conflict,
        message: message,
        statusCode: status,
        code: code,
        details: details,
      );
    }
    if (status == 422) {
      return ApiException(
        failure: ApiFailure.validation,
        message: message,
        statusCode: status,
        code: code,
        details: details,
      );
    }
    if (status >= 500) {
      return ApiException(
        failure: ApiFailure.server,
        message: message,
        statusCode: status,
        code: code,
        details: details,
      );
    }
    return ApiException(
      failure: ApiFailure.unknown,
      message: message,
      statusCode: status,
      code: code,
      details: details,
    );
  }
}
