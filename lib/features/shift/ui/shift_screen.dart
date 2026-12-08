import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/arabic_date.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../data/shift_repository.dart';
import '../domain/models.dart';
import 'shift_view.dart';

class ShiftData {
  const ShiftData({this.session, this.movements = const [], this.denominations = const []});

  final CashSession? session;
  final List<CashMovement> movements;
  final List<Denomination> denominations;
}

final shiftProvider = FutureProvider.autoDispose<ShiftData>((ref) async {
  final services = ref.read(servicesProvider);
  final repo = ShiftRepository(services.api);
  final session = await repo.activeSession();
  if (session == null) {
    return ShiftData(denominations: await repo.denominations());
  }
  return ShiftData(
    session: session,
    movements: await repo.movements(session.id),
    denominations: await repo.denominations(),
  );
});

class ShiftScreen extends ConsumerStatefulWidget {
  const ShiftScreen({super.key});

  @override
  ConsumerState<ShiftScreen> createState() => _ShiftScreenState();
}

class _ShiftScreenState extends ConsumerState<ShiftScreen> {
  final Map<int, int> _counts = {};

  Money get _counted => _counts.entries.fold(
        Money.zero,
        (sum, entry) => sum + Money(entry.key) * entry.value,
      );

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(shiftProvider);
    final session = data.value?.session;
    return Row(
      children: [
        Expanded(
          child: ShiftView(
            session: session,
            movements: data.value?.movements ?? const [],
            loading: data.isLoading,
            error: data.hasError ? '${data.error}' : null,
            onRefresh: () => ref.invalidate(shiftProvider),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 360,
          child: CountDrawerPanel(
            denominations: data.value?.denominations ?? const [],
            counts: _counts,
            counted: _counted,
            expected: session?.expectedCash ?? Money.zero,
            onCount: (value, count) => setState(() => _counts[value] = count),
            onClose: session == null
                ? null
                : () async {
                    final services = ref.read(servicesProvider);
                    await ShiftRepository(services.api)
                        .close(sessionId: session.id, countedCash: _counted);
                    ref.invalidate(shiftProvider);
                  },
          ),
        ),
      ],
    );
  }
}

