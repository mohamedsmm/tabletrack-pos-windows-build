import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/arabic_date.dart';
import '../../../core/license/license.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../data/license_repository.dart';
import 'license_view.dart';


final licenseProvider = FutureProvider.autoDispose<VerifiedLicense>((ref) async {
  final services = ref.read(servicesProvider);
  final session = ref.read(sessionProvider);
  try {
    final data = await services.api.get(
      '/platform/license',
      query: {'pos_machine_token': session.machineToken},
      withUser: session.isSignedIn,
      withMachine: true,
    );
    final snapshot = LicenseSnapshot.fromJson(Map<String, dynamic>.from(data as Map));
    LicensePayload? payload;
    LicenseVerdict? verdict;
    if (snapshot.token != null) {
      payload = await services.license.verify(snapshot.token!);
      if (payload != null) {
        verdict = services.license
            .check(
              payload: payload,
              restaurantId: session.restaurantId,
              machinePublicId: session.machinePublicId,
              now: DateTime.now(),
            )
            .verdict;
      } else {
        verdict = LicenseVerdict.badSignature;
      }
    }
    return VerifiedLicense(snapshot: snapshot, payload: payload, verdict: verdict);
  } catch (error) {
    return VerifiedLicense(snapshot: LicenseSnapshot.unknown(readableError(error)));
  }
});

class LicenseScreen extends ConsumerWidget {
  const LicenseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final license = ref.watch(licenseProvider);
    final session = ref.watch(sessionProvider);
    return LicenseView(
      verified: license.value,
      loading: license.isLoading,
      restaurantName: session.restaurantName ?? 'المطعم',
      machines: 3,
      onRefresh: () => ref.invalidate(licenseProvider),
    );
  }
}

