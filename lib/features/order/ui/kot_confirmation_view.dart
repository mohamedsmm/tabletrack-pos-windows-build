import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';

/// What the server created for a kitchen ticket. Read straight from the reply:
/// the app never numbers a ticket itself.
class KotTicket {
  const KotTicket({
    this.id = 0,
    this.number = '',
    this.token = '',
    this.itemsCount = 0,
    this.duplicate = false,
  });

  final int id;
  final String number;
  final String token;
  final int itemsCount;
  final bool duplicate;

  factory KotTicket.fromJson(Map<String, dynamic> json) {
    // The create reply nests the ticket in `data`; a duplicate answers with the
    // same data plus `duplicate: true`.
    final data = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    return KotTicket(
      id: (data['kot_id'] as num?)?.toInt() ?? 0,
      number: (data['kot_number'] ?? '').toString(),
      token: (data['token_number'] ?? '').toString(),
      itemsCount: (data['items_count'] as num?)?.toInt() ?? 0,
      duplicate: json['duplicate'] == true,
    );
  }

  bool get isEmpty => id == 0 && number.isEmpty && token.isEmpty;
}

/// The confirmation after sending an order to the kitchen: the ticket number
/// the kitchen will shout, how many items went, and the print action.
class KotConfirmationView extends StatelessWidget {
  const KotConfirmationView({
    super.key,
    required this.orderNumber,
    this.ticket,
    this.queued = false,
    this.error,
    this.busy = false,
    this.onPrint,
    this.onDone,
  });

  final String orderNumber;
  final KotTicket? ticket;

  /// Saved on the device, waiting for the network. The ticket number will come
  /// from the server, so it is not shown yet.
  final bool queued;
  final String? error;
  final bool busy;
  final VoidCallback? onPrint;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final ticket = this.ticket;
    final ok = ticket != null && !ticket.isEmpty;

    return Container(
      width: 420,
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
      decoration: BoxDecoration(
        color: p.panel,
        borderRadius: BorderRadius.circular(R.panel),
        border: Border.all(color: p.w06),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('تذكرة المطبخ', style: T.h2.copyWith(color: p.t1)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: (ok ? const Color(0xFF1F7A50) : Palette.accent)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(R.pill),
                ),
                child: Text(
                  ok
                      ? (ticket.duplicate ? 'تذكرة موجودة' : 'تم الإرسال')
                      : (queued ? 'في الانتظار' : 'لم تُرسل'),
                  style: T.tiny.copyWith(
                    color: ok ? const Color(0xFF1F7A50) : Palette.accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            orderNumber,
            style: T.tiny.copyWith(color: p.t4, fontSize: 11.5),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: p.card,
              borderRadius: BorderRadius.circular(R.card),
              border: Border.all(color: p.w06),
            ),
            child: Column(
              children: [
                Text(
                  'رقم التذكرة',
                  style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
                ),
                const SizedBox(height: 4),
                if (ok)
                  Text(
                    ticket.token.isNotEmpty ? ticket.token : ticket.number,
                    style: T.clock.copyWith(fontSize: 54, color: p.t1),
                  )
                else
                  // No number yet: words, not a dash in a number slot.
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      queued ? 'بانتظار السيرفر' : 'لم تُرسل',
                      style: T.h3.copyWith(color: p.t4, fontSize: 18),
                    ),
                  ),
                if (ok && ticket.number.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'تذكرة ${ticket.number}',
                    style: T.tiny.copyWith(color: p.t3, fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (ok)
            Row(
              children: [
                Icon(Icons.local_dining_outlined, size: 15, color: p.t4),
                const SizedBox(width: 7),
                Text(
                  '${ticket.itemsCount} صنف للمطبخ',
                  style: T.small.copyWith(color: p.t2, fontSize: 12.5),
                ),
                const Spacer(),
                if (ticket.id > 0)
                  Text(
                    '#${ticket.id}',
                    style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
                  ),
              ],
            )
          else
            Text(
              queued
                  ? 'التذكرة محفوظة على الجهاز وهتتبعت أول ما النت يرجع، ورقمها هييجي من السيرفر.'
                  : 'التذكرة لم تُرسل بعد.',
              style: T.tiny.copyWith(color: p.t3, fontSize: 11, height: 1.5),
            ),
          if (error != null) ...[
            const SizedBox(height: 10),
            Text(
              error!,
              style: T.tiny.copyWith(
                color: const Color(0xFFC7401F),
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              if (onPrint != null)
                Expanded(
                  child: SoftButton(
                    label: 'طباعة التذكرة',
                    height: 48,
                    fontSize: 13,
                    expand: true,
                    onTap: busy ? null : onPrint,
                  ),
                ),
              if (onPrint != null && onDone != null) const SizedBox(width: 8),
              if (onDone != null)
                Expanded(
                  child: PrimaryButton(
                    label: busy ? 'جارٍ…' : 'تم',
                    height: 48,
                    fontSize: 13,
                    color: Palette.accent,
                    foreground: const Color(0xFF0A0A0B),
                    onTap: busy ? null : onDone,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
