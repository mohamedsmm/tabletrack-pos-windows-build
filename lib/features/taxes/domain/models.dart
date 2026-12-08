import '../../../core/json.dart';

num _number(Object? value) => num.tryParse(asString(value) ?? '') ?? 0;

class Tax {
  const Tax({required this.id, required this.name, required this.percent});

  final int id;
  final String name;
  final num percent;

  factory Tax.fromJson(Map<String, dynamic> json) => Tax(
        id: asInt(json['id']) ?? 0,
        name: asString(pick(json, ['name', 'tax_name'])) ?? '',
        percent: _number(pick(json, ['percent', 'tax_percent'])),
      );
}

class ServiceCharge {
  const ServiceCharge({required this.name, required this.type, required this.value});

  final String name;
  final String type;
  final num value;

  factory ServiceCharge.fromJson(Map<String, dynamic> json) => ServiceCharge(
        name: asString(json['name']) ?? '',
        type: asString(json['type']) ?? 'percent',
        value: _number(json['value']),
      );
}

class TaxSettings {
  const TaxSettings({
    required this.mode,
    required this.inclusive,
    required this.chargesInBase,
    required this.taxes,
    required this.charges,
  });

  final String mode;
  final bool inclusive;
  final bool chargesInBase;
  final List<Tax> taxes;
  final List<ServiceCharge> charges;

  factory TaxSettings.fromJson(Map<String, dynamic> json) => TaxSettings(
        mode: asString(json['tax_mode']) ?? 'order',
        inclusive: asBool(json['tax_inclusive']),
        chargesInBase: asBool(json['include_charges_in_tax_base']),
        taxes: asMapList(json['taxes']).map(Tax.fromJson).toList(),
        charges: asMapList(json['service_charges']).map(ServiceCharge.fromJson).toList(),
      );
}

// SUMMARY
// Tax models read from the server: one tax with its percentage, a service
// charge, and the restaurant's tax settings (mode, inclusive, charges in base).
