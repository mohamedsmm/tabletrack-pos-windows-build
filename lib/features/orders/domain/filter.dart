import 'package:flutter/foundation.dart';

class OrdersFilter {
  const OrdersFilter({this.status, this.search = '', this.from, this.to});

  final String? status;
  final String search;
  final DateTime? from;
  final DateTime? to;
}
