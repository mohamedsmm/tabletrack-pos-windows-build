import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/db/database.dart';
import '../../../core/json.dart';
import '../../../core/money.dart';
import '../domain/models.dart';

/// إعدادات التوصيل من جدول الجهاز، وتُحدَّث من السيرفر لما يرد. للقراءة فقط:
/// لا يوجد مسار كتابة لها في واجهة نقاط البيع.
class LocalDeliverySettings {
  LocalDeliverySettings(this._db, this._api, {this.branchId = 0});

  final PosDatabase _db;
  final ApiClient _api;
  final int branchId;

  Future<DeliverySettings?> load() async {
    try {
      final data = asMap(await _api.get('/pos/delivery-settings'));
      final settings = data['data'];
      if (settings is! Map || !asBool(settings['is_enabled'])) {
        await _write(null);
        return null;
      }
      final parsed = DeliverySettings.fromJson(asMap(settings));
      await _write(parsed);
      return parsed;
    } on ApiException {
      final row = await (_db.select(_db.deliverySettingsRows)
            ..where((t) => t.branchId.equals(branchId)))
          .getSingleOrNull();
      if (row == null || !row.enabled) return null;
      return DeliverySettings(
        feeType: row.feeType,
        fixedFee: Money(row.fixedFeeMinor),
        perDistanceRate: Money(row.perDistanceRateMinor),
        unit: row.unit,
        freeOver: row.freeOverMinor == null ? null : Money(row.freeOverMinor!),
        tiers: _tiers(row.tiersJson),
      );
    }
  }

  List<({num from, num to, Money fee})> _tiers(String? raw) {
    if (raw == null || raw.isEmpty) return const [];
    try {
      return [
        for (final tier in asMapList(jsonDecode(raw)))
          (
            from: (tier['from'] as num?) ?? 0,
            to: (tier['to'] as num?) ?? 0,
            fee: Money(((tier['fee'] as num?) ?? 0).round()),
          ),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> _write(DeliverySettings? settings) async {
    await _db.into(_db.deliverySettingsRows).insertOnConflictUpdate(
          DeliverySettingsRowsCompanion.insert(
            branchId: Value(branchId),
            feeType: Value(settings?.feeType ?? 'fixed'),
            fixedFeeMinor: Value(settings?.fixedFee.minor ?? 0),
            perDistanceRateMinor: Value(settings?.perDistanceRate.minor ?? 0),
            unit: Value(settings?.unit ?? 'km'),
            freeOverMinor: Value(settings?.freeOver?.minor),
            tiersJson: Value(
              jsonEncode([
                if (settings != null)
                  for (final tier in settings.tiers)
                    {'from': tier.from, 'to': tier.to, 'fee': tier.fee.minor},
              ]),
            ),
            enabled: Value(settings != null),
            updatedAt: DateTime.now(),
          ),
        );
  }
}
