import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/widgets.dart';
import '../controllers/providers.dart';

class OperationalShiftChips extends ConsumerWidget {
  const OperationalShiftChips({super.key, required this.selected, required this.onPick});

  final int? selected;
  final ValueChanged<int?> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shifts = ref.watch(operationalShiftsProvider).value ?? const [];
    // A branch with no operating shifts set in the dashboard has nothing to choose between.
    if (shifts.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 38,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final (id, label) in [(null, 'كل الورديات'), for (final shift in shifts) (shift.id, shift.label)])
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: SoftButton(
                label: label,
                icon: id == null ? Icons.schedule : null,
                height: 38,
                fontSize: 13,
                active: selected == id,
                onTap: () => onPick(id),
              ),
            ),
        ],
      ),
    );
  }
}

// SUMMARY
// Row of the branch's operating shifts from the dashboard (morning, evening…) plus "all shifts",
// used to narrow the orders board and the sales report to one shift. Hidden when the branch has none.
