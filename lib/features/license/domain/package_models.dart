import '../../../core/json.dart';
import 'license_models.dart';

/// One row in the packages screen: a module the current plan includes, or one
/// it does not. The description is the plan's real limit for that module, and
/// it is empty when the server states no limit for it.
class PlanFeature {
  const PlanFeature({required this.title, this.description = ''});

  final String title;
  final String description;
}

/// A package the merchant could move to, exactly as the server names and
/// prices it. Nothing here is composed by the app.
class PlanOffer {
  const PlanOffer({
    required this.name,
    required this.priceLine,
    this.note = '',
    this.recommended = false,
  });

  final String name;
  final String priceLine;
  final String note;
  final bool recommended;
}

class PackageCurrency {
  const PackageCurrency({this.name = '', this.code = '', this.symbol = ''});

  final String name;
  final String code;
  final String symbol;

  factory PackageCurrency.fromJson(Map<String, dynamic> json) =>
      PackageCurrency(
        name: asString(json['name']) ?? '',
        code: asString(json['code']) ?? '',
        symbol: asString(json['symbol']) ?? '',
      );
}

/// The server's caps for a plan. `-1` means no cap; `0` means nothing allowed.
class PackageLimits {
  const PackageLimits({
    this.branch = -1,
    this.multipos = -1,
    this.menuItems = -1,
    this.order = -1,
    this.staff = -1,
    this.aiMonthlyTokens = -1,
    this.sms = 0,
    this.carryForwardSms = false,
  });

  final int branch;
  final int multipos;
  final int menuItems;
  final int order;
  final int staff;
  final int aiMonthlyTokens;
  final int sms;
  final bool carryForwardSms;

  factory PackageLimits.fromJson(Map<String, dynamic> json) => PackageLimits(
    branch: asInt(json['branch_limit']) ?? -1,
    multipos: asInt(json['multipos_limit']) ?? -1,
    menuItems: asInt(json['menu_items_limit']) ?? -1,
    order: asInt(json['order_limit']) ?? -1,
    staff: asInt(json['staff_limit']) ?? -1,
    aiMonthlyTokens: asInt(json['ai_monthly_token_limit']) ?? -1,
    sms: asInt(json['sms_count']) ?? 0,
    carryForwardSms: asBool(json['carry_forward_sms']),
  );

  /// How a cap reads to a merchant. The server's `-1` is never printed.
  static String text(int value) {
    if (value < 0) return 'بلا حد';
    if (value == 0) return 'غير مشمول';
    return 'الحد $value';
  }

  /// The real limit behind a module name, when the server ties one to it.
  String forModule(String name) => switch (name.trim().toLowerCase()) {
    'branch' => text(branch),
    'staff' => text(staff),
    'menu item' => text(menuItems),
    'order' => text(order),
    'multipos' => text(multipos),
    'sms' => text(sms),
    _ => '',
  };
}

/// One cap the server puts on a plan, ready to print. Only caps the server
/// actually sets are built into one of these; a `-1` cap becomes a row only
/// through [PosPackage.cappedLimits], which leaves `-1` out.
class LimitFact {
  const LimitFact(this.label, this.value);

  final String label;
  final int value;

  String get text => PackageLimits.text(value);
}

class PackageModule {
  const PackageModule({required this.id, required this.name});

  final int id;
  final String name;

  factory PackageModule.fromJson(Map<String, dynamic> json) => PackageModule(
    id: asInt(json['id']) ?? 0,
    name: asString(json['name']) ?? '',
  );
}

class PosPackage {
  const PosPackage({
    required this.id,
    required this.name,
    required this.description,
    required this.packageType,
    required this.price,
    required this.monthlyPrice,
    required this.annualPrice,
    required this.billingCycle,
    required this.currency,
    required this.trialDays,
    required this.isFree,
    required this.isRecommended,
    required this.sortOrder,
    required this.limits,
    required this.modules,
    required this.additionalFeatures,
    required this.isCurrent,
  });

  final int id;
  final String name;
  final String description;
  final String packageType;
  final int price;
  final int? monthlyPrice;
  final int? annualPrice;
  final int billingCycle;
  final PackageCurrency currency;
  final int? trialDays;
  final bool isFree;
  final bool isRecommended;
  final int? sortOrder;
  final PackageLimits limits;
  final List<PackageModule> modules;
  final List<String> additionalFeatures;
  final bool isCurrent;

  factory PosPackage.fromJson(Map<String, dynamic> json) => PosPackage(
    id: asInt(json['id']) ?? 0,
    name: asString(json['name']) ?? '',
    description: asString(json['description']) ?? '',
    packageType: asString(json['package_type']) ?? '',
    price: asInt(json['price']) ?? 0,
    monthlyPrice: asInt(json['monthly_price']),
    annualPrice: asInt(json['annual_price']),
    billingCycle: asInt(json['billing_cycle']) ?? 0,
    currency: PackageCurrency.fromJson(asMap(json['currency'])),
    trialDays: asInt(json['trial_days']),
    isFree: asBool(json['is_free']),
    isRecommended: asBool(json['is_recommended']),
    sortOrder: asInt(json['sort_order']),
    limits: PackageLimits.fromJson(asMap(json['limits'])),
    modules: asMapList(json['modules']).map(PackageModule.fromJson).toList(),
    additionalFeatures: (json['additional_features'] is List)
        ? (json['additional_features'] as List)
              .map((e) => asString(e) ?? '')
              .where((e) => e.isNotEmpty)
              .toList()
        : const <String>[],
    isCurrent: asBool(json['is_current']),
  );

  /// What this plan costs, in the server's own currency and its own numbers.
  String get priceLine {
    if (monthlyPrice != null && annualPrice != null) {
      return '${_amount(monthlyPrice!)} شهريًا';
    }
    if (monthlyPrice != null) return '${_amount(monthlyPrice!)} شهريًا';
    if (annualPrice != null) return '${_amount(annualPrice!)} سنويًا';
    if (price > 0) {
      return packageType.toLowerCase() == 'lifetime'
          ? '${_amount(price)} مدى الحياة'
          : '${_amount(price)} مرة واحدة';
    }
    if (isFree) return 'مجاني';
    return '';
  }

  /// The second price or the trial length, when the server states one.
  String get priceNote {
    final parts = <String>[];
    if (monthlyPrice != null && annualPrice != null) {
      parts.add('${_amount(annualPrice!)} سنويًا');
    }
    if (trialDays != null && trialDays! > 0) {
      parts.add('تجربة ${trialDays!} يوم');
    }
    return parts.join(' · ');
  }

  /// Every cap the server sets on this plan, in the order a merchant reads
  /// them. `-1` (no cap) never becomes a row.
  List<LimitFact> get cappedLimits => <LimitFact>[
    LimitFact('الفروع', limits.branch),
    LimitFact('الأجهزة', limits.multipos),
    LimitFact('الأصناف', limits.menuItems),
    LimitFact('الطلبات', limits.order),
    LimitFact('الموظفون', limits.staff),
    LimitFact('رصيد الذكاء', limits.aiMonthlyTokens),
    LimitFact('الرسائل', limits.sms),
  ].where((fact) => fact.value >= 0).toList();

  /// True when the server caps nothing that matters: every count is `-1`.
  bool get everyLimitUnlimited => <int>[
    limits.branch,
    limits.multipos,
    limits.menuItems,
    limits.order,
    limits.staff,
    limits.aiMonthlyTokens,
  ].every((value) => value < 0);

  String _amount(int value) => '${currency.symbol}$value';
}

class PackagesPayload {
  const PackagesPayload({required this.packages, this.currentPackageId});

  final List<PosPackage> packages;
  final int? currentPackageId;

  bool get isEmpty => packages.isEmpty;

  PosPackage? get current {
    for (final package in packages) {
      if (package.isCurrent) return package;
    }
    for (final package in packages) {
      if (package.id == currentPackageId) return package;
    }
    return null;
  }

  factory PackagesPayload.fromJson(Map<String, dynamic> json) {
    final list = asMapList(json['packages']).map(PosPackage.fromJson).toList()
      ..sort((a, b) {
        final left = a.sortOrder ?? 1 << 30;
        final right = b.sortOrder ?? 1 << 30;
        return left.compareTo(right);
      });
    return PackagesPayload(
      packages: list,
      currentPackageId: asInt(json['current_package_id']),
    );
  }
}

/// Everything the packages screen shows, resolved once from the two routes so
/// the views stay pure widgets.
class PackagesModel {
  const PackagesModel({
    required this.planName,
    required this.planNote,
    required this.state,
    required this.stateLabel,
    required this.posEnabled,
    required this.expiresAt,
    required this.graceDays,
    required this.included,
    required this.locked,
    required this.offers,
    required this.packages,
    required this.currentPackageId,
    required this.hasPlan,
  });

  final String planName;
  final String planNote;
  final String state;
  final String stateLabel;
  final bool posEnabled;
  final DateTime? expiresAt;
  final int graceDays;
  final List<PlanFeature> included;
  final List<PlanFeature> locked;
  final List<PlanOffer> offers;
  final List<PosPackage> packages;
  final int? currentPackageId;
  final bool hasPlan;

  /// The server marks the plan with `is_current`; `current_package_id` is the
  /// fallback when a build ships without the flag.
  bool isCurrentPlan(PosPackage package) =>
      package.isCurrent ||
      (currentPackageId != null && package.id == currentPackageId);

  bool get isExpiringSoon =>
      expiresAt != null && expiresAt!.difference(DateTime.now()).inDays <= 7;

  static PackagesModel empty() => const PackagesModel(
    planName: '',
    planNote: '',
    state: 'unknown',
    stateLabel: 'غير معروف',
    posEnabled: false,
    expiresAt: null,
    graceDays: 0,
    included: <PlanFeature>[],
    locked: <PlanFeature>[],
    offers: <PlanOffer>[],
    packages: <PosPackage>[],
    currentPackageId: null,
    hasPlan: false,
  );

  /// [packages] is the `data` object of `GET /pos/packages`, [license] the
  /// `data` object of `GET /platform/license`. Both are read verbatim.
  factory PackagesModel.fromServer({
    required Map<String, dynamic> packages,
    required Map<String, dynamic> license,
  }) {
    final payload = PackagesPayload.fromJson(packages);
    final snapshot = LicenseSnapshot.fromJson(license);
    final current = payload.current;

    final included = <PlanFeature>[];
    if (current != null) {
      for (final module in current.modules) {
        included.add(
          PlanFeature(
            title: module.name,
            description: current.limits.forModule(module.name),
          ),
        );
      }
      for (final feature in current.additionalFeatures) {
        included.add(PlanFeature(title: feature));
      }
    }

    // A module the merchant's plan does not carry is the only honest source of
    // a locked row, and the server names the same module set on every plan it
    // ships today, so this list is empty until a plan really is narrower.
    final currentModuleIds = <int>{
      for (final module in current?.modules ?? const <PackageModule>[])
        module.id,
    };
    final allModules = <int, PackageModule>{
      for (final package in payload.packages)
        for (final module in package.modules) module.id: module,
    };
    final locked = allModules.values
        .where((module) => !currentModuleIds.contains(module.id))
        .map((module) => PlanFeature(title: module.name))
        .toList();

    final offers = payload.packages
        .where((package) => package.id != current?.id)
        .map(
          (package) => PlanOffer(
            name: package.name,
            priceLine: package.priceLine,
            note: package.priceNote,
            recommended: package.isRecommended,
          ),
        )
        .toList();

    return PackagesModel(
      planName: current?.name ?? '',
      planNote: current?.priceNote ?? '',
      state: snapshot.state,
      stateLabel: snapshot.stateLabel,
      posEnabled: snapshot.posEnabled,
      expiresAt: snapshot.expiresAt,
      graceDays: snapshot.graceDays,
      included: included,
      locked: locked,
      offers: offers,
      packages: payload.packages,
      currentPackageId: payload.currentPackageId,
      hasPlan: current != null,
    );
  }
}
