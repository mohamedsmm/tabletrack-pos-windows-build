import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/db/kv_cache.dart';
import '../controllers/license_gate.dart';
import '../controllers/packages_controller.dart';
import '../data/license_repository.dart';
import '../../plan_payment/ui/plan_payment_dialog.dart';
import 'license_view.dart';


final licenseProvider = FutureProvider.autoDispose<VerifiedLicense>((ref) async {
  final services = ref.read(servicesProvider);
  try {
    return await LicenseRepository(
      services.api,
      KvCache(services.db),
      services.license,
    ).load(ref.read(sessionProvider));
  } catch (error) {
    return VerifiedLicense(snapshot: LicenseSnapshot.unknown(readableError(error)));
  }
});

class LicenseScreen extends ConsumerWidget {
  const LicenseScreen({super.key});

  void _refresh(WidgetRef ref) {
    ref.invalidate(licenseProvider);
    ref.invalidate(packagesProvider);
    ref.invalidate(licenseGateProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final license = ref.watch(licenseProvider);
    final packages = ref.watch(packagesProvider).value;
    final session = ref.watch(sessionProvider);
    return LicenseView(
      verified: license.value,
      loading: license.isLoading,
      restaurantName: session.restaurantName ?? 'المطعم',
      planName: packages?.planName,
      offers: packages?.offers ?? const [],
      onRefresh: () => _refresh(ref),
      onPayByCard: () async {
        if (await showPlanPaymentDialog(context)) _refresh(ref);
      },
    );
  }
}

