import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../theme/tokens.dart';
import '../../ui/widgets.dart';

class PrintQueueBar extends ConsumerWidget {
  const PrintQueueBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final queue = ref.watch(servicesProvider).printer.queue;
    return ListenableBuilder(
      listenable: Listenable.merge([queue.waiting, queue.dropped]),
      builder: (context, _) {
        final waiting = queue.waiting.value;
        final dropped = queue.dropped.value;
        if (waiting == 0 && dropped == 0) return const SizedBox.shrink();
        final p = Palette.of(context);
        final text = dropped > 0
            ? 'تعذّرت طباعة $dropped من التذاكر بعد 30 دقيقة من المحاولة. أعد طباعتها من شاشة الطلب.'
            : 'توجد $waiting من التذاكر لم تُطبع بعد. تأكد من تشغيل الطابعة واتصالها، وستُطبع تلقائيًا.';
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: CardBox(
            padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
            child: Row(children: [
              Icon(Icons.print_disabled_outlined, color: dropped > 0 ? p.bad : Palette.accent),
              const SizedBox(width: 10),
              Expanded(child: Text(text, style: T.small.copyWith(color: p.t1))),
              if (dropped > 0) GhostButton(label: 'فهمت', height: 36, onTap: queue.forgetDropped),
            ]),
          ),
        );
      },
    );
  }
}

// SUMMARY
// The bar above every page that tells the cashier when tickets are waiting for a printer that does
// not answer, and when tickets were given up on and must be printed again by hand.
