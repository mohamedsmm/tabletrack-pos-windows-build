import 'package:flutter/material.dart';

import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../catalog/domain/models.dart';

/// Variation and modifier picker. Required groups cannot be skipped, and the
/// price shown here is exactly what goes into the cart line.
class ItemDialog extends StatefulWidget {
  const ItemDialog({super.key, required this.item});

  final MenuItem item;

  @override
  State<ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends State<ItemDialog> {
  Variation? _variation;
  final Map<int, Set<ModifierOption>> _selected = {};
  int _quantity = 1;
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.item.variations.isNotEmpty) _variation = widget.item.variations.first;
  }

  Money get _unitPrice {
    final base = _variation?.price ?? widget.item.priceFor(null);
    final extras = _selected.values
        .expand((set) => set)
        .fold(Money.zero, (sum, option) => sum + option.price);
    return base + extras;
  }

  bool get _valid {
    for (final group in widget.item.modifierGroups) {
      if (group.required && (_selected[group.id]?.isEmpty ?? true)) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final item = widget.item;
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: SizedBox(
        width: 560,
        child: Panel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.name, style: T.h2.copyWith(color: p.t1)),
                        if (item.description != null)
                          Text(item.description!,
                              style: T.small.copyWith(color: p.t4)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, color: p.t4, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (item.variations.isNotEmpty) ...[
                        SectionLabel('الحجم'),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final variation in item.variations)
                              SoftButton(
                                label: '${variation.name} · ${variation.price.format()}',
                                height: 44,
                                active: _variation?.id == variation.id,
                                onTap: () => setState(() => _variation = variation),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                      for (final group in item.modifierGroups) ...[
                        SectionLabel(
                          group.required ? '${group.name} (مطلوب)' : group.name,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final option in group.options)
                              SoftButton(
                                label: option.price.isZero
                                    ? option.name
                                    : '${option.name} +${option.price.format()}',
                                height: 42,
                                active: _selected[group.id]?.contains(option) ?? false,
                                onTap: () => setState(() {
                                  final set = _selected.putIfAbsent(group.id, () => {});
                                  if (set.contains(option)) {
                                    set.remove(option);
                                  } else {
                                    if (!group.multiSelect) set.clear();
                                    set.add(option);
                                  }
                                }),
                              ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                      PosField(label: 'ملاحظة على الصنف', controller: _note),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _Qty(
                    quantity: _quantity,
                    onMinus: () => setState(() => _quantity = _quantity > 1 ? _quantity - 1 : 1),
                    onPlus: () => setState(() => _quantity++),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: PrimaryButton(
                      label: 'إضافة · ${(_unitPrice * _quantity).format()} ج.م',
                      height: 56,
                      expand: true,
                      enabled: _valid,
                      onTap: () => Navigator.of(context).pop(
                        ItemSelection(
                          item: item,
                          variation: _variation,
                          modifiers: [
                            for (final set in _selected.values) ...set,
                          ],
                          quantity: _quantity,
                          note: _note.text.trim().isEmpty ? null : _note.text.trim(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Qty extends StatelessWidget {
  const _Qty({required this.quantity, required this.onMinus, required this.onPlus});

  final int quantity;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: p.w05,
        borderRadius: BorderRadius.circular(R.tile),
      ),
      child: Row(
        children: [
          IconButton(onPressed: onMinus, icon: const Icon(Icons.remove, size: 18)),
          Num('$quantity', style: T.label.copyWith(fontSize: 16)),
          IconButton(onPressed: onPlus, icon: const Icon(Icons.add, size: 18)),
        ],
      ),
    );
  }
}
