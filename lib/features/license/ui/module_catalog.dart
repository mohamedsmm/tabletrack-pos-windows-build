import 'package:flutter/material.dart';

/// How each module the server names is shown: an Arabic label and an icon from
/// one outline family, so a card reads as one list.
///
/// The server owns the module list; this file only decides how a name looks.
/// Anything the map does not know is shown exactly as the server sent it, with
/// the neutral tick icon, so a module added on the server never turns into a
/// blank row or a made-up Arabic word.
const Map<String, (String, IconData)> _catalog = <String, (String, IconData)>{
  // modules[]
  'menu': ('القائمة', Icons.menu_book_outlined),
  'menu item': ('الأصناف', Icons.local_dining_outlined),
  'item category': ('تصنيفات الأصناف', Icons.category_outlined),
  'area': ('المناطق', Icons.layers_outlined),
  'table': ('الطاولات', Icons.table_restaurant_outlined),
  'reservation': ('الحجوزات', Icons.event_available_outlined),
  'kot': ('تذاكر المطبخ', Icons.soup_kitchen_outlined),
  'order': ('الطلبات', Icons.receipt_outlined),
  'customer': ('العملاء', Icons.people_outline),
  'staff': ('الموظفون', Icons.badge_outlined),
  'report': ('التقارير', Icons.insights_outlined),
  'delivery executive': ('مندوبو التوصيل', Icons.delivery_dining_outlined),
  'waiter request': ('طلبات الويتر', Icons.notifications_active_outlined),
  'expense': ('المصروفات', Icons.payments_outlined),
  'payment': ('المدفوعات', Icons.credit_card_outlined),
  'settings': ('الإعدادات', Icons.settings_outlined),
  'multipos': ('أجهزة نقاط البيع', Icons.devices_outlined),
  'cash register': ('الخزنة', Icons.point_of_sale_outlined),
  // additional_features[]
  'change branch': ('تغيير الفرع', Icons.alt_route_outlined),
  'export report': ('تصدير التقارير', Icons.file_download_outlined),
  'table reservation': ('حجز الطاولات', Icons.event_seat_outlined),
  'payment gateway integration': (
    'ربط بوابة الدفع',
    Icons.credit_score_outlined,
  ),
  'theme setting': ('تخصيص المظهر', Icons.palette_outlined),
  'customer display': ('شاشة العميل', Icons.monitor_outlined),
  'cloud': ('كلاود', Icons.cloud_outlined),
  'sms': ('الرسائل', Icons.sms_outlined),
  'branch': ('الفروع', Icons.storefront_outlined),
  'ai': ('رصيد الذكاء', Icons.auto_awesome_outlined),
};

/// Headline features carry one line of explanation under their name. Every
/// other module is name-only, which keeps the list scannable.
const Map<String, String> _subtitles = <String, String>{
  'cloud': 'بياناتك على السحابة وتتابع مطعمك وفروعك من أي مكان',
};

const IconData fallbackModuleIcon = Icons.check_circle_outline;

/// The one-line subtitle for a headline module, empty for everything else.
String moduleSubtitle(String name) =>
    _subtitles[name.trim().toLowerCase()] ?? '';

/// The Arabic label for a module, or the server's own name when unmapped.
String moduleLabel(String name) {
  final entry = _catalog[name.trim().toLowerCase()];
  return entry?.$1 ?? name;
}

IconData moduleIcon(String name) =>
    _catalog[name.trim().toLowerCase()]?.$2 ?? fallbackModuleIcon;
