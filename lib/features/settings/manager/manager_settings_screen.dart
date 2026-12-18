import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/arabic_date.dart';
import '../../../core/json.dart';
import '../../../core/ui/widgets.dart';
import '../../devices/ui/devices_screen.dart';
import '../../license/controllers/packages_controller.dart';
import '../../license/domain/package_models.dart';
import '../../license/ui/license_screen.dart';
import '../../menu/ui/menu_editor_screen.dart';
import '../../payments/ui/payment_methods_screen.dart';
import '../../platforms/ui/platform_links_screen.dart';
import '../../printers/ui/printers_screen.dart';
import '../../staff/data/staff_repository.dart';
import '../../staff/ui/staff_screen.dart';
import '../../taxes/data/taxes_repository.dart';
import 'manager_overview.dart';
import 'manager_sections.dart';
import 'manager_shell.dart';
import 'sections/appearance_section.dart';
import 'sections/device_sync_section.dart';
import '../../receipt/ui/receipt_settings_view.dart';
import 'sections/operations_sections.dart';
import '../../printers/data/local_printers.dart';
import 'sections/dashboard_managed_section.dart';
import 'sections/floor_section.dart';
import 'sections/roles_section.dart';
import 'sections/simple_sections.dart';
import 'sections/taxes_section.dart';

/// The restaurant's settings, one screen. It reads the counts it shows from the
/// same repositories the sections write through, so the overview can never
/// claim a number the section below it disagrees with.
final managerOverviewProvider = FutureProvider.autoDispose<ManagerOverviewData>((ref) async {
  final services = ref.read(servicesProvider);
  final session = ref.read(sessionProvider);
  final api = services.api;

  Future<V?> safe<V>(Future<V> Function() run) async {
    try {
      return await run();
    } catch (_) {
      return null;
    }
  }

  final taxes = await safe(() => TaxesRepository(api).settings());
  final staff = session.can('Show Staff Member') ? await safe(() => StaffRepository(api).members()) : null;
  final payments = await safe(() async => asMapList(await api.get('/pos/payment-methods')));
  final printers = await safe(() => LocalPrinters(services.db, api).printers(cached: true));
  final machines = await safe(() async => asMapList(await api.get('/pos/multi-pos/machines')));
  final plan = await safe(() => ref.read(packagesProvider.future));
  final counts = await safe(() => ref.read(syncCountsProvider.future));

  final current = plan == null ? null : _currentPackage(plan);
  final devicesUsed = machines?.length ?? 0;
  final devicesLimit = current?.limits.multipos ?? 0;
  final printersOffline = printers?.where((printer) => !printer.isActive).length ?? 0;

  final alerts = <ManagerAlert>[
    if (printersOffline > 0)
      ManagerAlert(
        text: '$printersOffline طابعة غير متصلة، وتذاكر المطبخ لن تُطبع عليها.',
        tone: PillTone.warn,
        sectionId: 'printers',
      ),
    if (counts != null && counts.total > 0)
      ManagerAlert(
        text: '${counts.total} عنصر بانتظار الرفع إلى السيرفر.',
        tone: PillTone.warn,
        sectionId: 'sync',
      ),
    if (counts != null && counts.refusals.isNotEmpty)
      ManagerAlert(
        text: '${counts.refusals.length} عملية رفضها السيرفر وتحتاج مراجعة.',
        tone: PillTone.bad,
        sectionId: 'sync',
      ),
    if (taxes != null && taxes.taxes.isEmpty)
      const ManagerAlert(
        text: 'لا توجد ضريبة على هذا الفرع، فالفواتير تُحسب بدون ضريبة.',
        tone: PillTone.bad,
        sectionId: 'taxes',
      ),
    if (payments != null && payments.isEmpty)
      const ManagerAlert(
        text: 'لا توجد طرق دفع مفعّلة، فلا يمكن تحصيل أي طلب.',
        tone: PillTone.bad,
        sectionId: 'payments',
      ),
    if (devicesLimit > 0 && devicesUsed >= devicesLimit)
      const ManagerAlert(
        text: 'وصلت للحد الأقصى من أجهزة الكاشير في الباقة.',
        tone: PillTone.warn,
        sectionId: 'devices',
      ),
  ];

  return ManagerOverviewData(
    restaurantName: session.restaurantName ?? 'المطعم',
    branchName: session.branchName ?? 'الفرع',
    packageName: plan?.planName ?? 'بدون باقة',
    trialDays: current?.trialDays,
    trialEndsLabel: plan?.expiresAt == null ? null : 'تنتهي ${ArabicDate.longDate(plan!.expiresAt!)}',
    openNow: session.activatedAt != null,
    openLabel: session.activatedAt == null
        ? 'الجهاز غير مفعّل'
        : 'مفعّل ${ArabicDate.fullDate(session.activatedAt!)}',
    devicesUsed: devicesUsed,
    devicesLimit: devicesLimit,
    staffCount: staff?.length ?? 0,
    taxCount: taxes?.taxes.length ?? 0,
    paymentCount: payments?.length ?? 0,
    printerCount: printers?.length ?? 0,
    printersOffline: printersOffline,
    online: ref.read(connectivityProvider),
    lastSyncLabel: counts?.lastSync == null ? 'لم تتم بعد' : ArabicDate.since(counts!.lastSync!),
    pendingUploads: counts?.total ?? 0,
    roles: session.roles,
    capabilities: [
      if (session.can('Manage Settings')) 'إعدادات المطعم والضرائب والطباعة',
      if (session.can('Update Menu Item')) 'المنيو والأسعار',
      if (session.can('Show Staff Member')) 'الموظفون والأكواد',
      if (session.can('Delete Staff Member')) 'حذف موظف',
    ],
    alerts: alerts,
  );
});

PosPackage? _currentPackage(PackagesModel plan) {
  for (final package in plan.packages) {
    if (plan.isCurrentPlan(package)) return package;
  }
  return null;
}

class ManagerSettingsScreen extends ConsumerStatefulWidget {
  const ManagerSettingsScreen({super.key, this.initialSection = 'overview'});

  final String initialSection;

  @override
  ConsumerState<ManagerSettingsScreen> createState() => _ManagerSettingsScreenState();
}

class _ManagerSettingsScreenState extends ConsumerState<ManagerSettingsScreen> {
  late String _selected = widget.initialSection;
  Set<String> _allowed = const {};

  void _open(String id) => setState(() => _selected = id);

  static const _hosted = {'menu', 'payments', 'platforms', 'printers', 'staff', 'devices', 'license'};

  Widget _body(String id) => switch (id) {
        'overview' => _OverviewSection(onOpen: _open, allowed: _allowed),
        'taxes' => const TaxesSection(),
        'restaurant' => const RestaurantSection(),
        'orderTypes' => const OrderTypesSection(),
        'kitchens' => const KitchensSection(),
        'delivery' => const DeliverySection(),
        'receipt' => const ReceiptSection(),
        'appearance' => const AppearanceSection(),
        'sync' => const DeviceSyncSection(),
        'backup' => const BackupSection(),
        'about' => const AboutSection(),
        'menu' => const MenuEditorScreen(),
        'payments' => const PaymentMethodsScreen(),
        'platforms' => const PlatformLinksScreen(),
        'printers' => const PrintersScreen(),
        'areas' => const AreasSection(),
        'languages' => const DashboardManagedSection(
          title: 'اللغات والعملات',
          summary: 'لغة واجهة البرنامج وعملة الفرع التي تظهر على الفواتير.',
          items: [
            'اللغة والعملة الحاليتان تصلان مع بيانات الفرع عند المزامنة.',
            'إضافة لغة أو عملة جديدة تتم من لوحة التحكم.',
          ],
        ),
        'exports' => const DashboardManagedSection(
          title: 'التصدير والاستيراد',
          summary: 'تصدير أقسام البيانات إلى ملف CSV، واستيرادها مرة أخرى بعد مراجعتها.',
          items: [
            'التصدير يشمل الأصناف، الموظفين، العملاء والطلبات حسب القسم المختار.',
            'الاستيراد يمر بمراجعة قبل التطبيق، فلا يدخل شيء بالخطأ.',
            'الملفات تُنزّل وتُرفع من لوحة التحكم.',
          ],
        ),
        'notifications' => const DashboardManagedSection(
          title: 'الإشعارات',
          summary: 'تنبيهات الطلبات الجديدة والورديات تصل إلى هذا الجهاز.',
          items: [
            'تسجيل الجهاز لاستقبال الإشعارات يتم من لوحة التحكم.',
            'الإشعارات المرسلة من الإدارة تُقرأ من لوحة التحكم أيضًا.',
          ],
        ),
        'policies' => const DashboardManagedSection(
          title: 'السياسات',
          summary: 'قواعد الخصم والموافقات التي تحكم عمل الكاشير.',
          items: [
            'أي خصم يحتاج موافقة، ومن يستطيع الموافقة.',
            'حدود الخصم والإلغاء، وما يحتاج مراجعة بعد الوردية.',
          ],
        ),
        'myPin' => const DashboardManagedSection(
          title: 'رمز الدخول الخاص بي',
          summary: 'رمز الموظف الذي يُستخدم لفتح البرنامج على هذا الجهاز.',
          items: [
            'الرمز الحالي يُدار من لوحة التحكم.',
            'تغيير الرمز من البرنامج يفتح بعد اعتماد شكل الطلب من الخادم.',
          ],
        ),
        'roles' => const RolesSection(),
        'staff' => const StaffScreen(),
        'devices' => const DevicesScreen(),
        'license' => const LicenseScreen(),
        _ => _OverviewSection(onOpen: _open, allowed: _allowed),
      };

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    final overview = ref.watch(managerOverviewProvider).value;

    final allowed = _allowed = <String>{
      for (final group in managerGroups)
        for (final section in group.sections)
          if (section.permission == null || session.can(section.permission!)) section.id,
    };
    if (!allowed.contains(_selected)) {
      final denied = managerSection(_selected);
      _selected = 'overview';
      if (denied != null) {
        // Said out loud: a section the user may not open used to fall back to the overview without a word.
        Future.microtask(() => ref.read(noticeProvider.notifier).show(
              'لا تملك صلاحية فتح «${denied.title}». اطلب من مدير المطعم صلاحية ${denied.permission}.',
              isError: true,
            ));
      }
    }

    final section = managerSection(_selected) ?? managerSections.first;
    final badges = <String, ({String label, PillTone tone})>{};
    if (overview != null) {
      for (final group in managerGroups) {
        for (final entry in group.sections) {
          final badge = overview.badgeFor(entry.id);
          if (badge != null) badges[entry.id] = badge;
        }
      }
    }

    return ManagerSettingsView(
      selected: _selected,
      onSelect: _open,
      title: section.title,
      subtitle: section.subtitle,
      allowed: allowed,
      badges: badges,
      framed: !_hosted.contains(_selected),
      body: _body(_selected),
    );
  }
}

class _OverviewSection extends ConsumerWidget {
  const _OverviewSection({required this.onOpen, required this.allowed});

  final ValueChanged<String> onOpen;
  final Set<String> allowed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(managerOverviewProvider);
    return overview.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => EmptyState(message: 'تعذّر تحميل حالة المطعم: $error'),
      data: (data) => ManagerOverviewView(data: data, onOpen: onOpen, allowed: allowed),
    );
  }
}

final managerSections = [for (final group in managerGroups) ...group.sections];

// SUMMARY
// The restaurant settings screen: an overview with counts and alerts read only for what the signed-in
// person may see, and the sections for taxes, staff, payments, printers, devices and the plan.
