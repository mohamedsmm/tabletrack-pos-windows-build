import '../../../core/json.dart';
import '../../../core/printing/receipt.dart';

class BranchPrinter {
  const BranchPrinter({
    this.id,
    this.name = '',
    this.paper = PaperWidth.mm80,
    this.kitchenIds = const [],
    this.isDefault = false,
    this.isActive = true,
    this.opensDrawer = false,
  });

  final int? id;
  final String name;
  final PaperWidth paper;
  final List<int> kitchenIds;

  // The default printer takes the customer receipt and any item that has no kitchen.
  final bool isDefault;
  final bool isActive;
  final bool opensDrawer;

  factory BranchPrinter.fromJson(Map<String, dynamic> json) => BranchPrinter(
        id: asInt(json['id']),
        name: asString(json['name']) ?? '',
        paper: asString(json['print_format']) == 'thermal56mm' ? PaperWidth.mm58 : PaperWidth.mm80,
        kitchenIds: [
          for (final id in (json['kots'] as List? ?? const []))
            if (asInt(id) != null) asInt(id)!,
        ],
        isDefault: asBool(json['is_default']),
        isActive: asBool(json['is_active'], fallback: true),
        // The list sends the column as 'yes'/'no'; a saved printer comes back as a boolean.
        opensDrawer: json['open_cash_drawer'] == 'yes' || json['open_cash_drawer'] == true,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'printing_choice': 'directPrint',
        'print_format': paper == PaperWidth.mm58 ? 'thermal56mm' : 'thermal80mm',
        'kots': kitchenIds,
        'is_default': isDefault,
        'is_active': isActive,
        'open_cash_drawer': opensDrawer,
      };

  BranchPrinter copyWith({
    String? name,
    PaperWidth? paper,
    List<int>? kitchenIds,
    bool? isDefault,
    bool? isActive,
    bool? opensDrawer,
  }) =>
      BranchPrinter(
        id: id,
        name: name ?? this.name,
        paper: paper ?? this.paper,
        kitchenIds: kitchenIds ?? this.kitchenIds,
        isDefault: isDefault ?? this.isDefault,
        isActive: isActive ?? this.isActive,
        opensDrawer: opensDrawer ?? this.opensDrawer,
      );
}

class Kitchen {
  const Kitchen({required this.id, required this.name, this.isDefault = false, this.printerId});

  final int id;
  final String name;
  final bool isDefault;
  final int? printerId;

  factory Kitchen.fromJson(Map<String, dynamic> json) => Kitchen(
        id: asInt(json['id']) ?? 0,
        name: asString(json['name']) ?? '',
        isDefault: asBool(json['is_default']),
        printerId: asInt(json['printer_id']),
      );
}

class ReceiptOptions {
  const ReceiptOptions({
    this.showCustomer = true,
    this.showTable = true,
    this.showPayments = true,
  });

  final bool showCustomer;
  final bool showTable;
  final bool showPayments;

  factory ReceiptOptions.fromJson(Map<String, dynamic> json) => ReceiptOptions(
        showCustomer: asBool(json['show_customer_name'], fallback: true),
        showTable: asBool(json['show_table_number'], fallback: true),
        showPayments: asBool(json['show_payment_details'] ?? json['show_payments'], fallback: true),
      );
}

// SUMMARY
// Printing setup shared with the dashboard: a branch printer with its paper,
// kitchens and default flag, a kitchen station, and which parts
// of the customer receipt the dashboard asks to show.
