/// Every failure the API layer can produce, in the shapes the build guide lists
/// (401 / 403 manager approval / 403 lock / 409 / 422 / no connection).
enum ApiFailure {
  unauthorized,
  forbidden,
  managerApprovalRequired,
  tableLocked,
  conflict,
  validation,
  offline,
  server,
  unknown,
}

class ApiException implements Exception {
  ApiException({
    required this.failure,
    required this.message,
    this.statusCode,
    this.code,
  });

  final ApiFailure failure;
  final String message;
  final int? statusCode;
  final String? code;

  bool get isOffline => failure == ApiFailure.offline;
  bool get needsManager =>
      failure == ApiFailure.managerApprovalRequired ||
      code == 'manager_approval_required';

  /// A message safe to show the cashier.
  String get displayMessage => switch (failure) {
        ApiFailure.offline => 'لا يوجد اتصال بالإنترنت. تم الحفظ على الجهاز.',
        ApiFailure.unauthorized => 'انتهت الجلسة. سجّل الدخول من جديد.',
        ApiFailure.managerApprovalRequired => 'تحتاج موافقة المدير.',
        ApiFailure.tableLocked => message,
        ApiFailure.conflict => message,
        ApiFailure.validation => message,
        ApiFailure.forbidden => message,
        ApiFailure.server => 'خطأ في السيرفر. حاول تاني.',
        ApiFailure.unknown => message,
      };

  @override
  String toString() => 'ApiException($failure, $statusCode, $code): $message';
}
