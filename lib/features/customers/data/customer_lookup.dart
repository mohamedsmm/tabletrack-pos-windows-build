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

// SUMMARY
// Finds the customer saved with a phone number, from the server or, offline, from the
// customer list this till last downloaded.
