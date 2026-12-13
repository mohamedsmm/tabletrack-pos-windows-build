import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/json.dart';

typedef BranchDetails = ({String name, String address, String crNumber, String vatNumber});

class RestaurantDetails {
  RestaurantDetails(this._api);

  final ApiClient _api;

  Future<BranchDetails> saveBranch(BranchDetails details) async {
    final reply = asMap(await _api.put('/platform/branch', body: {
      'name': details.name,
      'address': details.address,
      'cr_number': details.crNumber,
      'vat_number': details.vatNumber,
    }));
    final branch = asMap(reply['branch']);
    return (
      name: asString(branch['name']) ?? details.name,
      address: asString(branch['address']) ?? details.address,
      crNumber: asString(branch['cr_number']) ?? '',
      vatNumber: asString(branch['vat_number']) ?? '',
    );
  }

  Future<void> uploadLogo(String path) => _upload('/platform/restaurant/logo', path);

  Future<void> uploadPaymentQr(String path) => _upload('/platform/receipt-settings/payment-qr', path);

  Future<void> _upload(String endpoint, String path) async {
    final form = FormData()..files.add(MapEntry('image', await MultipartFile.fromFile(path)));
    await _api.postForm(endpoint, form: form);
  }
}

// SUMMARY
// Sends the branch's own details (name, address, commercial and VAT numbers) to the server and
// uploads the restaurant logo and the branch's payment QR picture printed on receipts.
