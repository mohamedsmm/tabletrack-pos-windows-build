import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/models.dart';
import '../data/platforms_repository.dart';
import '../domain/models.dart';

final platformsRepositoryProvider = Provider<PlatformsRepository>(
  (ref) => PlatformsRepository(ref.read(servicesProvider).api),
);

final platformLinksProvider = FutureProvider<List<PlatformLink>>(
  (ref) => ref.read(platformsRepositoryProvider).links(),
);

final platformOrdersProvider = FutureProvider<List<PlatformOrder>>(
  (ref) => ref.read(platformsRepositoryProvider).orders(),
);

final platformItemsProvider = FutureProvider.autoDispose.family<List<PlatformItem>, int>(
  (ref, linkId) => ref.read(platformsRepositoryProvider).items(linkId),
);

final mappableMenuItemsProvider = FutureProvider.autoDispose<List<MenuItem>>((ref) {
  final services = ref.read(servicesProvider);
  return CatalogRepository(services.api, services.db).items();
});

// SUMMARY
// Riverpod providers for delivery platforms: the branch's links, the open platform orders, a linked store's items,
// and the menu items a platform item can be linked to.
