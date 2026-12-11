import 'package:flutter/material.dart';
import '../../../core/api/api_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/json.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../domain/models.dart';
import '../../sale/controllers/sale_controller.dart';
import 'customers_view.dart';
import 'new_customer_dialog.dart';


class CustomersController extends Notifier<CustomersSearch> {
  @override
  CustomersSearch build() => const CustomersSearch();

  void setQuery(String value) => state = CustomersSearch(query: value, sort: state.sort);

  void setSort(String value) => state = CustomersSearch(query: state.query, sort: value);
}

final customersSearchProvider =
    NotifierProvider<CustomersController, CustomersSearch>(CustomersController.new);

final customersProvider = FutureProvider<List<Customer>>((ref) async {
  final search = ref.watch(customersSearchProvider);
  final services = ref.read(servicesProvider);
  final query = search.query.length >= 2 ? search.query : '';
  final data = await KvCache(services.db).fetch(
    'customers:$query',
    () => services.api.get('/pos/customers', query: {if (query.isNotEmpty) 'search': query}),
  );
  return asMapList(data).map(Customer.fromJson).toList();
});

class CustomersScreen extends ConsumerWidget {
  const CustomersScreen({super.key, required this.onOpenSale});

  final VoidCallback onOpenSale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customers = ref.watch(customersProvider);
    final search = ref.watch(customersSearchProvider);
    final controller = ref.read(customersSearchProvider.notifier);
    return CustomersView(
      customers: customers.value ?? const [],
      search: search,
      loading: customers.isLoading && !customers.hasValue,
      error: customers.hasError ? cashierMessage(customers.error) : null,
      onQuery: controller.setQuery,
      onSort: controller.setSort,
      onRefresh: () => ref.invalidate(customersProvider),
      onNewOrder: ref.read(sessionProvider).can('Create Order')
          ? (customer) {
              ref.read(saleProvider.notifier).setCustomer(customer);
              onOpenSale();
            }
          : null,
      onNewCustomer: () async {
        if (await askNewCustomer(context)) ref.invalidate(customersProvider);
      },
    );
  }
}

