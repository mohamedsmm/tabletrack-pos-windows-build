import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/db/kv_cache.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../data/shift_repository.dart';
import '../domain/models.dart';

class DrawerChoice extends ConsumerStatefulWidget {
  const DrawerChoice({super.key});

  @override
  ConsumerState<DrawerChoice> createState() => _DrawerChoiceState();
}

class _DrawerChoiceState extends ConsumerState<DrawerChoice> {
  late final ShiftRepository _repository;
  List<CashDrawer> _drawers = const [];
  CashDrawer? _picked;

  @override
  void initState() {
    super.initState();
    final services = ref.read(servicesProvider);
    _repository = ShiftRepository(services.api, services.sync, KvCache(services.db));
    _load();
  }

  Future<void> _load() async {
    final drawers = await _repository.drawers();
    final picked = await _repository.drawer();
    if (!mounted) return;
    setState(() {
      _drawers = drawers;
      _picked = picked;
    });
  }

  Future<void> _pick(CashDrawer drawer) async {
    await _repository.chooseDrawer(drawer);
    if (mounted) setState(() => _picked = drawer);
  }

  @override
  Widget build(BuildContext context) {
    // A branch with one drawer has nothing to choose.
    if (_drawers.length < 2) return const SizedBox.shrink();
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('درج هذا الجهاز', style: T.label.copyWith(color: p.t4)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final drawer in _drawers)
                SoftButton(label: drawer.name, height: 44, active: drawer.id == _picked?.id, onTap: () => _pick(drawer)),
            ],
          ),
          if (_picked == null) ...[
            const SizedBox(height: 6),
            Text('اختر الدرج الذي يعمل عليه هذا الجهاز، ويُحفظ الاختيار له.', style: T.small.copyWith(color: p.bad)),
          ],
        ],
      ),
    );
  }
}

// SUMMARY
// The drawer picker shown above the opening float when a branch has more than one drawer. It lists the
// branch's active drawers, marks the one this device works on and remembers a new pick for the device.
