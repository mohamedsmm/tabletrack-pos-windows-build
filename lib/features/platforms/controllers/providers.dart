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

class PlatformWholeDayController extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool wholeDay) => state = wholeDay;
}

final platformWholeDayProvider = NotifierProvider<PlatformWholeDayController, bool>(PlatformWholeDayController.new);

class PlatformSelectedOrderController extends Notifier<int?> {
  @override
  int? build() => null;
  void select(int? orderId) => state = orderId;
}

final platformSelectedOrderProvider =
    NotifierProvider<PlatformSelectedOrderController, int?>(PlatformSelectedOrderController.new);

final platformOrdersProvider = FutureProvider<List<PlatformOrder>>(
  (ref) => ref.read(platformsRepositoryProvider).orders(wholeDay: ref.watch(platformWholeDayProvider)),
);

final platformItemsProvider = FutureProvider.autoDispose.family<List<PlatformItem>, int>(
  (ref, linkId) => ref.read(platformsRepositoryProvider).items(linkId),
);

final mappableMenuItemsProvider = FutureProvider.autoDispose<List<MenuItem>>((ref) {
  final services = ref.read(servicesProvider);
  return CatalogRepository(services.api, services.db).items();
});

// SUMMARY
// Riverpod providers for delivery platforms: the branch's links, the platform orders (open only, or the whole day
// when the cashier asks), the order picked on the orders page, a linked store's items, and the menu items a platform
// item can be linked to.
