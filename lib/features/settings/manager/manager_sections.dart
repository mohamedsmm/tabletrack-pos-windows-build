import 'package:flutter/material.dart';

/// One row in the manager settings tree. The id is what the hub switches on;
/// `permission` hides the row from a user the server does not let change it.
class ManagerSection {
  const ManagerSection({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.permission,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final String? permission;
}

class ManagerGroup {
  const ManagerGroup(this.title, this.sections);

  final String title;
  final List<ManagerSection> sections;
}

/// The restaurant's settings, grouped the way a manager thinks about them:
/// the place, the day-to-day operation, the people, then the system.
const managerGroups = <ManagerGroup>[
  ManagerGroup('المطعم', [
    ManagerSection(
      id: 'overview',
      title: 'الرئيسية',
      subtitle: 'حالة المطعم والأجهزة',
      icon: Icons.grid_view_rounded,
    ),
    ManagerSection(
      id: 'restaurant',
      title: 'ملف المطعم',
      subtitle: 'الاسم والفرع والعملة',
      icon: Icons.storefront_outlined,
      permission: 'Manage Settings',
    ),
    ManagerSection(
      id: 'menu',
      title: 'المنيو',
      subtitle: 'الأقسام والأصناف والأسعار',
      icon: Icons.restaurant_menu,
      permission: 'Update Menu Item',
    ),
  ]),
  ManagerGroup('التشغيل', [
    ManagerSection(
      id: 'languages',
      title: 'اللغات والعملات',
      subtitle: 'لغة البرنامج وعملة الفرع',
      icon: Icons.translate,
      permission: 'Manage Settings',
    ),
    ManagerSection(
      id: 'areas',
      title: 'الصالات والطاولات',
      subtitle: 'تقسيم الصالة وعدد الكراسي',
      icon: Icons.table_restaurant_outlined,
      permission: 'Show Area',
    ),
    ManagerSection(
      id: 'taxes',
      title: 'الضرائب والرسوم',
      subtitle: 'طريقة الحساب والنسب',
      icon: Icons.percent,
      permission: 'Manage Settings',
    ),
    ManagerSection(
      id: 'orderTypes',
      title: 'أنواع الطلبات',
      subtitle: 'الأنواع المتاحة على شاشة البيع',
      icon: Icons.receipt_long_outlined,
      permission: 'Manage Settings',
    ),
    ManagerSection(
      id: 'payments',
      title: 'طرق الدفع',
      subtitle: 'المتاح في شاشة الدفع',
      icon: Icons.payments_outlined,
      permission: 'Manage Settings',
    ),
    ManagerSection(
      id: 'platforms',
      title: 'ربط التطبيقات',
      subtitle: 'تويستا وتطبيقات التوصيل',
      icon: Icons.phone_iphone,
      permission: 'Manage Settings',
    ),
    ManagerSection(
      id: 'kitchens',
      title: 'محطات المطبخ',
      subtitle: 'المحطات وطابعاتها',
      icon: Icons.soup_kitchen_outlined,
      permission: 'Manage Settings',
    ),
    ManagerSection(
      id: 'printers',
      title: 'الطابعات',
      subtitle: 'الطابعات والإيصال',
      icon: Icons.print_outlined,
      permission: 'Manage Settings',
    ),
    ManagerSection(
      id: 'receipt',
      title: 'الإيصال',
      subtitle: 'ما يظهر على الفاتورة',
      icon: Icons.receipt_outlined,
      permission: 'Manage Settings',
    ),
    ManagerSection(
      id: 'delivery',
      title: 'التوصيل',
      subtitle: 'الرسوم وشرائح المسافة',
      icon: Icons.delivery_dining_outlined,
      permission: 'Manage Settings',
    ),
  ]),
  ManagerGroup('الفريق', [
    ManagerSection(
      id: 'roles',
      title: 'الأدوار',
      subtitle: 'أسماء الأدوار وعدد الموظفين',
      icon: Icons.shield_outlined,
      permission: 'Manage Settings',
    ),
    ManagerSection(
      id: 'staff',
      title: 'الموظفون والصلاحيات',
      subtitle: 'الإضافة والتعديل والأكواد',
      icon: Icons.badge_outlined,
      permission: 'Show Staff Member',
    ),
  ]),
  ManagerGroup('النظام', [
    ManagerSection(
      id: 'devices',
      title: 'أجهزة الكاشير',
      subtitle: 'الأجهزة المتصلة وإضافة جهاز',
      icon: Icons.devices_other,
      permission: 'Manage Settings',
    ),
    ManagerSection(
      id: 'license',
      title: 'الباقة',
      subtitle: 'التجربة والترخيص والتجديد',
      icon: Icons.verified_outlined,
      permission: 'Manage Settings',
    ),
    ManagerSection(
      id: 'exports',
      title: 'التصدير والاستيراد',
      subtitle: 'ملفات CSV للبيانات',
      icon: Icons.swap_vert,
      permission: 'Show Reports',
    ),
    ManagerSection(
      id: 'notifications',
      title: 'الإشعارات',
      subtitle: 'تنبيهات هذا الجهاز',
      icon: Icons.notifications_none,
      permission: 'Manage Settings',
    ),
    ManagerSection(
      id: 'policies',
      title: 'السياسات',
      subtitle: 'قواعد الخصم والموافقات',
      icon: Icons.gavel_outlined,
      permission: 'Manage Settings',
    ),
    ManagerSection(
      id: 'myPin',
      title: 'رمز الدخول الخاص بي',
      subtitle: 'تغيير رمز الموظف',
      icon: Icons.password_outlined,
    ),
    ManagerSection(
      id: 'appearance',
      title: 'المظهر والاتصال',
      subtitle: 'اللون والوضع والعمل بدون إنترنت',
      icon: Icons.palette_outlined,
    ),
    ManagerSection(
      id: 'sync',
      title: 'الجهاز والمزامنة',
      subtitle: 'الاتصال والبيانات المحلية',
      icon: Icons.sync,
    ),
    ManagerSection(
      id: 'backup',
      title: 'النسخ الاحتياطي',
      subtitle: 'نسخة قاعدة البيانات والاستعادة',
      icon: Icons.backup_outlined,
      permission: 'Manage Settings',
    ),
    ManagerSection(
      id: 'about',
      title: 'عن البرنامج',
      subtitle: 'الإصدار والجهاز والسيرفر',
      icon: Icons.info_outline,
    ),
  ]),
];

ManagerSection? managerSection(String id) {
  for (final group in managerGroups) {
    for (final section in group.sections) {
      if (section.id == id) return section;
    }
  }
  return null;
}
