// The till prints from its own copy of the receipt settings, so two things have to hold:
// a change made elsewhere reloads that copy, and a branch never prints another branch's header.
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/core/api/api_client.dart';
import 'package:tabletrack_pos/core/db/database.dart';
import 'package:tabletrack_pos/core/db/kv_cache.dart';
import 'package:tabletrack_pos/features/receipt/data/local_receipt_settings.dart';

/// Answers the two receipt endpoints from a body the test can change between ticks.
class _Stub implements HttpClientAdapter {
  _Stub(this.settings, this.version);

  Map<String, dynamic> settings;
  int version;
  int settingsReads = 0;

  static const _headers = {Headers.contentTypeHeader: [Headers.jsonContentType]};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path.endsWith('/platform/receipt-settings/version')) {
      return ResponseBody.fromString(jsonEncode({'version': version}), 200, headers: _headers);
    }
    settingsReads++;
    return ResponseBody.fromString(jsonEncode(settings), 200, headers: _headers);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late PosDatabase db;
  late _Stub stub;
  late ApiClient api;

  setUp(() {
    db = PosDatabase.memory();
    stub = _Stub(
      {'show_tax': 1, 'footer_text': 'الفوتر القديم', 'version': 1},
      1,
    );
    api = ApiClient(dio: Dio()..httpClientAdapter = stub, baseUrl: 'http://till.test');
  });

  test('a change elsewhere reloads the copy before the next print', () async {
    final local = LocalReceiptSettings(db, api, branchId: 3);

    // First tick on a fresh device: no copy yet, so the whole body is read once.
    await local.refreshIfStale();
    expect((await local.forPrinting()).footerText, 'الفوتر القديم');
    expect(stub.settingsReads, 1);

    // The version did not move, so the next tick costs one number and nothing else.
    await local.refreshIfStale();
    expect(stub.settingsReads, 1);

    // Someone changed the settings from the owner app.
    stub.version = 2;
    stub.settings = {'show_tax': 1, 'footer_text': 'الفوتر الجديد', 'version': 2};

    await local.refreshIfStale();
    expect(stub.settingsReads, 2);
    expect((await local.forPrinting()).footerText, 'الفوتر الجديد');
  });

  test('each branch keeps its own copy', () async {
    final three = LocalReceiptSettings(db, api, branchId: 3);
    await three.refreshIfStale();

    final cache = KvCache(db);
    expect(await cache.read('receipt_settings_3'), isNotNull);
    expect(await cache.read('receipt_settings_7'), isNull);

    // The other branch has its own settings and never prints this one's header.
    stub.version = 1;
    stub.settings = {
      'show_tax': 1,
      'footer_text': 'فوتر الفرع التاني',
      'version': 1,
      'profile': {'branch_name': 'فرع مدينة نصر'},
    };

    final seven = LocalReceiptSettings(db, api, branchId: 7);
    await seven.refreshIfStale();

    expect((await seven.forPrinting()).branchName, 'فرع مدينة نصر');
    expect((await three.forPrinting()).branchName, isNot('فرع مدينة نصر'));
  });
}
