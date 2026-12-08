import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../orders/controllers/providers.dart';
import '../domain/models.dart';
import 'floor_view.dart';

class FloorScreen extends ConsumerWidget {
  const FloorScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tables = ref.watch(tablesProvider);
    final reservations = ref.watch(reservationsProvider);
    return Row(
      children: [
        Expanded(
          child: FloorView(
            tables: tables.value ?? const [],
            loading: tables.isLoading,
            error: tables.hasError ? '${tables.error}' : null,
            onRefresh: () => ref.invalidate(tablesProvider),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 360,
          child: TableDetailPanel(
            table: (tables.value ?? const []).isEmpty ? null : (tables.value ?? const []).first,
            reservations: reservations.value ?? const [],
          ),
        ),
      ],
    );
  }
}

