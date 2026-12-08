import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../data/packages_repository.dart';
import '../domain/package_models.dart';

/// The packages screen's one source of truth. Both layouts read this, so the
/// two of them can never disagree about the plan or its limits.
final packagesProvider = FutureProvider.autoDispose<PackagesModel>((ref) async {
  final services = ref.read(servicesProvider);
  return PackagesRepository(services.api).load();
});
