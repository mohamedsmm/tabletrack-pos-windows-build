import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';

/// Asks how many people share the bill. Returns the count, or null.
class SplitDialog extends StatefulWidget {
  const SplitDialog({super.key});

  @override
  State<SplitDialog> createState() => _SplitDialogState();
}

class _SplitDialogState extends State<SplitDialog> {
  int _parts = 2;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Dialog(
      child: SizedBox(
        width: 360,
        child: Panel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('تقسيم الحساب', style: T.h2.copyWith(color: p.t1)),
              const SizedBox(height: 4),
              Text('يُحصَّل نصيب كل شخص على حدة.',
                  style: T.small.copyWith(color: p.t4)),
              const SizedBox(height: 16),
              Row(
                children: [
                  SoftButton(
                    label: '−',
                    height: 44,
                    onTap: _parts > 2 ? () => setState(() => _parts--) : null,
                  ),
                  Expanded(
                    child: Center(
                      child: Num('$_parts أشخاص',
                          style: T.h2.copyWith(color: p.t1)),
                    ),
                  ),
                  SoftButton(
                    label: '+',
                    height: 44,
                    onTap: _parts < 20 ? () => setState(() => _parts++) : null,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'ابدأ التحصيل',
                height: 48,
                expand: true,
                onTap: () => Navigator.of(context).pop(_parts),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Confirms folding the table's open orders into one. Returns true to merge.
class MergeDialog extends StatelessWidget {
  const MergeDialog({super.key, required this.numbers, required this.target});

  final List<String> numbers;
  final String target;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Dialog(
      child: SizedBox(
        width: 380,
        child: Panel(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('دمج الطلبات', style: T.h2.copyWith(color: p.t1)),
              const SizedBox(height: 8),
              Text(
                'ستُدمج الطلبات ${numbers.map((n) => '#$n').join('، ')} في الطلب #$target، ولا يمكن التراجع عن ذلك.',
                style: T.small.copyWith(color: p.t3),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GhostButton(
                      label: 'إلغاء',
                      height: 46,
                      onTap: () => Navigator.of(context).pop(false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: PrimaryButton(
                      label: 'دمج',
                      height: 46,
                      onTap: () => Navigator.of(context).pop(true),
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
