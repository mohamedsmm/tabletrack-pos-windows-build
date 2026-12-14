import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

import '../domain/receipt_texts.dart';
import 'receipt_paper.dart';

const _ink = Color(0xFF000000);
const _paper = Color(0xFFFFFFFF);

class PickupSlipPaper extends StatelessWidget {
  const PickupSlipPaper({super.key, required this.art, required this.width});

  final ReceiptArtwork art;
  final double width;

  @override
  Widget build(BuildContext context) {
    final options = art.options;
    final order = art.order;
    final texts = ReceiptTexts(english: options.english);
    final s = width / 480;
    final number = ReceiptTexts.shortNumber(order.orderNumber);
    final footer = options.footerText.isNotEmpty ? options.footerText : texts.thanks;
    return Directionality(
      textDirection: options.english ? TextDirection.ltr : TextDirection.rtl,
      child: DefaultTextStyle(
        style: TextStyle(fontFamily: T.family, fontFamilyFallback: T.fallback, color: _ink, fontSize: 15 * s, height: 1.4),
        child: Container(
          width: width,
          color: _paper,
          padding: EdgeInsets.fromLTRB(18 * s, 12 * s, 18 * s, 18 * s),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (art.logo != null)
                Center(child: SizedBox(height: 52 * s, child: RawImage(image: art.logo, fit: BoxFit.contain))),
              if (art.restaurantName.isNotEmpty)
                Text(art.restaurantName, textAlign: TextAlign.center, style: TextStyle(fontSize: 18 * s, fontWeight: FontWeight.w500)),
              SizedBox(height: 10 * s),
              Container(
                padding: EdgeInsets.symmetric(vertical: 8 * s),
                decoration: BoxDecoration(border: Border.all(color: _ink, width: 3 * s), borderRadius: BorderRadius.circular(18 * s)),
                child: Column(children: [
                  Text(texts.orderNo, style: TextStyle(fontSize: 13 * s)),
                  Text(number, style: TextStyle(fontSize: 92 * s, fontWeight: FontWeight.w600, height: 1.05)),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12 * s, vertical: 2 * s),
                    decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(8 * s)),
                    child: Text(
                      '${texts.orderType(order)}  ·  ${texts.clock(art.printedAt)}',
                      style: TextStyle(color: _paper, fontSize: 14 * s, fontWeight: FontWeight.w500),
                    ),
                  ),
                ]),
              ),
              SizedBox(height: 10 * s),
              Text(texts.pickupSlipNote, textAlign: TextAlign.center, style: TextStyle(fontSize: 14 * s)),
              SizedBox(height: 8 * s),
              ReceiptDashed(s: s),
              Row(children: [
                Expanded(child: Text(texts.payOnPickup, style: TextStyle(fontSize: 15 * s, fontWeight: FontWeight.w500))),
                Text(order.total.format(), textDirection: TextDirection.ltr, style: TextStyle(fontSize: 22 * s, fontWeight: FontWeight.w600)),
                SizedBox(width: 4 * s),
                Text(texts.currency, style: TextStyle(fontSize: 13 * s)),
              ]),
              SizedBox(height: 8 * s),
              Text(footer, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5 * s)),
            ],
          ),
        ),
      ),
    );
  }
}

// SUMMARY
// The small slip a takeaway customer keeps while an unpaid order is cooked: the restaurant's logo and
// name, the short order number large in a frame with the order type and time, a line saying the number
// will be called, the amount to pay at pickup and the receipt's footer or a thank-you.
