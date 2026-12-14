import 'package:flutter/foundation.dart';

class OrdersFilter {
  const OrdersFilter({this.status, this.search = '', this.from, this.to, this.shiftId});

  final String? status;
  final String search;
  final DateTime? from;
  final DateTime? to;
  final int? shiftId;
}
