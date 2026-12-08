import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/json.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../domain/models.dart';
import 'customers_view.dart';


class CustomersController extends Notifier<CustomersSearch> {
  @override
  CustomersSearch build() => const CustomersSearch();

  void setQuery(String value) => state = CustomersSearch(query: value, sort: state.sort);

  void setSort(String value) => state = CustomersSearch(query: state.query, sort: value);
}

final customersSearchProvider =
    NotifierProvider<CustomersController, CustomersSearch>(CustomersController.new);

final customersProvider = FutureProvider.autoDispose<List<Customer>>((ref) async {
  final search = ref.watch(customersSearchProvider);
  final services = ref.read(servicesProvider);
  final data = await services.api.get('/pos/customers', query: {
    if (search.query.length >= 2) 'search': search.query,
  });
  return asMapList(data).map(Customer.fromJson).toList();
});

class CustomersScreen extends ConsumerWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customers = ref.watch(customersProvider);
    final search = ref.watch(customersSearchProvider);
    final controller = ref.read(customersSearchProvider.notifier);
    return Row(
      children: [
        Expanded(
          child: CustomersView(
            customers: customers.value ?? const [],
            search: search,
            loading: customers.isLoading,
            error: customers.hasError ? '${customers.error}' : null,
            onQuery: controller.setQuery,
            onSort: controller.setSort,
            onRefresh: () => ref.invalidate(customersProvider),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 380,
          child: CustomerPanel(
            customer: (customers.value ?? const []).isEmpty
                ? null
                : (customers.value ?? const []).first,
          ),
        ),
      ],
    );
  }
}

