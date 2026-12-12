import 'package:flutter/services.dart';

class CardNumberFormatter extends TextInputFormatter {
  const CardNumberFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final clipped = digits.length > 19 ? digits.substring(0, 19) : digits;
    final text = [for (var i = 0; i < clipped.length; i += 4) clipped.substring(i, i + 4 > clipped.length ? clipped.length : i + 4)].join(' ');
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

class CardExpiryFormatter extends TextInputFormatter {
  const CardExpiryFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final clipped = digits.length > 4 ? digits.substring(0, 4) : digits;
    // Deleting the slash must not put it straight back.
    final deleting = newValue.text.length < oldValue.text.length;
    final text = clipped.length > 2 || (clipped.length == 2 && !deleting) ? '${clipped.substring(0, 2)}/${clipped.substring(2)}' : clipped;
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

// SUMMARY
// Typing helpers for the card form: the card number in groups of four digits and the expiry as MM/YY.
