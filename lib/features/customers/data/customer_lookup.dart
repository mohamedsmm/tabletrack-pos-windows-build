import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/json.dart';
import '../domain/models.dart';

Future<Customer?> findCustomerByPhone(ApiClient api, KvCache cache, String phone) async {
  if (phone.length < 4) return null;
  // Offline the phone is matched against the customer list the till last saw.
  final data = await api.get('/pos/customers', query: {'search': phone}).catchError(
        (Object error) async => await cache.read('customers:') ?? (throw error),
        test: (error) => error is ApiException && error.isOffline,
      );
  for (final customer in asMapList(data).map(Customer.fromJson)) {
    if (customer.phone.endsWith(phone) || phone.endsWith(customer.phone)) return customer;
  }
  return null;
}

Future<List<Customer>> searchCustomers(ApiClient api, KvCache cache, String query) async {
  final search = query.trim().length >= 2 ? query.trim() : '';
  try {
    final data = await cache.fetch(
      'customers:$search',
      () => api.get('/pos/customers', query: {if (search.isNotEmpty) 'search': search}),
    );
    return asMapList(data).map(Customer.fromJson).toList();
  } on ApiException catch (error) {
    if (!error.isOffline || search.isEmpty) rethrow;
    // A search never made online is answered from the full list this till last downloaded.
    final all = asMapList(await cache.read('customers:') ?? (throw error)).map(Customer.fromJson);
    return [for (final customer in all) if (customer.name.contains(search) || customer.phone.contains(search)) customer];
  }
}

// SUMMARY
// Finds the customer saved with a phone number, and searches customers by name or phone, from the
// server or, offline, from the customer list this till last downloaded.
