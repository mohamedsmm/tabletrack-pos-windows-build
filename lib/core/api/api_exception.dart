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
    this.details,
  });

  final ApiFailure failure;
  final String message;
  final int? statusCode;
  final String? code;

  /// The refusal body when the server sent one, so a screen can name what is
  /// blocking instead of showing a generic message.
  final Map<String, dynamic>? details;

  bool get isOffline => failure == ApiFailure.offline;
  bool get needsManager =>
      failure == ApiFailure.managerApprovalRequired ||
      code == 'manager_approval_required';

  /// The refusals a cashier meets often, said in Arabic. Anything else keeps a
  /// plain Arabic line with the server's own words under it, so an English
  /// sentence is never the only thing on screen.
  String? _knownArabic() {
    // The server already words some refusals in Arabic for the cashier.
    if (RegExp(r'[\u0600-\u06FF]').hasMatch(message)) return message;
    final text = message.toLowerCase();
    if (text.contains('link code is wrong')) {
      return 'كود الربط غير صحيح أو انتهت صلاحيته. أصدر كودًا جديدًا من لوحة تويستا.';
    }
    if (text.contains('may not receive orders')) {
      return 'تويستا لا تسمح لهذا السيرفر باستقبال الطلبات. راجع عنوان السيرفر في إعدادات تويستا.';
    }
    if (text.contains('could not save the link')) {
      return 'قبلت تويستا الكود لكن سيرفر الكاشير لم يحفظ الربط ($message). أصدر كودًا جديدًا بعد إصلاح السيرفر.';
    }
    if (text.contains('could not reach twista')) {
      return 'تعذّر الوصول إلى سيرفر تويستا. تحقق من عنوانه في إعدادات سيرفر الكاشير.';
    }
    if (text.contains('needs a table')) {
      return 'طلب الصالة يحتاج إلى طاولة. اختر طاولة أولًا.';
    }
    if (text.contains('view reports')) {
      return 'لا تملك صلاحية عرض التقارير.';
    }
    if (text.contains('order type')) {
      return 'اختر نوع الطلب أولًا (صالة / توصيل / استلام).';
    }
    if (text.contains('locked')) {
      return 'الطاولة مشغولة. اختر طاولة أخرى أو حرّرها أولًا.';
    }
    if (text.contains('already paid') || text.contains('fully paid')) {
      return 'الطلب مدفوع بالكامل.';
    }
    if (text.contains('register already has an active session')) {
      return 'هذا الدرج عليه وردية مفتوحة لكاشير آخر. تُغلق تلك الوردية أولًا، أو يُختار درج آخر لهذا الجهاز.';
    }
    if (text.contains('already have an active session')) {
      return 'لديك وردية مفتوحة بالفعل. أغلقها من الجهاز الذي فُتحت عليه أولًا.';
    }
    if (text.contains('cash register') ||
        text.contains('session') ||
        text.contains('shift')) {
      return 'لا توجد وردية مفتوحة. افتح وردية أولًا.';
    }
    if (text.contains('amount') || text.contains('insufficient')) {
      return 'المبلغ غير صحيح. راجع المبلغ المدفوع.';
    }
    return null;
  }

  String _withServerText(String fallback) {
    final arabic = _knownArabic();
    if (arabic != null) return arabic;
    final raw = message.trim();
    if (raw.isEmpty) return fallback;
    return '$fallback\n$raw';
  }

  /// A message safe to show the cashier.
  String get displayMessage => switch (failure) {
    ApiFailure.offline => 'لا يوجد اتصال بالإنترنت. تم الحفظ على الجهاز.',
    ApiFailure.unauthorized => 'انتهت الجلسة. سجّل الدخول من جديد.',
    ApiFailure.managerApprovalRequired => 'تحتاج موافقة المدير.',
    ApiFailure.tableLocked => _withServerText('الطاولة مشغولة.'),
    ApiFailure.conflict => _withServerText('السيرفر رفض العملية.'),
    ApiFailure.validation => _withServerText('السيرفر رفض العملية.'),
    ApiFailure.forbidden => _withServerText('لا تملك صلاحية هذه العملية.'),
    ApiFailure.server => _withServerText('خطأ في السيرفر. حاول مرة أخرى.'),
    ApiFailure.unknown => _withServerText('حصل خطأ غير متوقع.'),
  };

  @override
  String toString() => 'ApiException($failure, $statusCode, $code): $message';
}


/// What the cashier reads when something fails. An [ApiException] already
/// knows how to say itself in Arabic; anything else gets a plain line. A Dart
/// class name must never reach the screen.
String cashierMessage(Object? error) {
  if (error is ApiException) return error.displayMessage;
  return 'حصل خطأ غير متوقع.';
}
