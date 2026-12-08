/// Date and time text exactly as the design writes it: "الثلاثاء، 8 ديسمبر",
/// "09:41", "11:30 م". Hand-rolled so the output never depends on a locale
/// initialisation step.
class ArabicDate {
  const ArabicDate._();

  static const List<String> weekdays = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static String weekday(DateTime date) => weekdays[date.weekday - 1];

  static String month(DateTime date) => months[date.month - 1];

  /// "الثلاثاء، 8 ديسمبر"
  static String longDate(DateTime date) =>
      '${weekday(date)}، ${date.day} ${month(date)}';

  /// "8 ديسمبر 2026"
  static String fullDate(DateTime date) =>
      '${date.day} ${month(date)} ${date.year}';

  /// "08/12/2026"
  static String numericDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  /// "09:41"
  static String clock(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  /// "11:30 م"
  static String clockMeridiem(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final suffix = time.hour < 12 ? 'ص' : 'م';
    return '${hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')} $suffix';
  }

  /// "منذ 12 د" / "منذ 2 س" / "الآن"
  static String since(DateTime time, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(time);
    if (diff.inMinutes < 1) return 'الآن';
    if (diff.inMinutes < 60) return 'منذ ${diff.inMinutes} د';
    if (diff.inHours < 24) return 'منذ ${diff.inHours} س';
    return 'منذ ${diff.inDays} يوم';
  }
}
