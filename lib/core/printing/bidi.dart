/// Keeps Latin and numeric runs in reading order inside an Arabic line.
///
/// Without this the text engine lays an Arabic line out right to left and the
/// neutrals inside a number run flip: "#151" comes out "151#", and a date and a
/// time separated by a space come out time first. Wrapping the run in a left to
/// right isolate (LRI … PDI) pins it.
library;

const int _lri = 0x2066;
const int _pdi = 0x2069;

bool _isLatinOrDigit(int rune) =>
    (rune >= 0x30 && rune <= 0x39) ||
    (rune >= 0x41 && rune <= 0x5A) ||
    (rune >= 0x61 && rune <= 0x7A);

bool _isConnector(int rune) =>
    rune == 0x23 || // #
    rune == 0x2D || // -
    rune == 0x3A || // :
    rune == 0x2F || // /
    rune == 0x2E || // .
    rune == 0x2C || // ,
    rune == 0x2B || // +
    rune == 0x25 || // %
    rune == 0x5F || // _
    rune == 0xD7 || // ×
    rune == 0x2013 || // –
    rune == 0x2014; // —

bool _isStrong(int rune) => _isLatinOrDigit(rune);

String isolateLtrRuns(String text) {
  final runes = text.runes.toList();
  final out = <int>[];
  var i = 0;
  while (i < runes.length) {
    final rune = runes[i];
    if (!_isLatinOrDigit(rune) && !_isConnector(rune)) {
      out.add(rune);
      i++;
      continue;
    }
    // Collect the run, letting a space join two Latin parts ("08/12/2026 13:05").
    final run = <int>[];
    var hasStrong = false;
    while (i < runes.length) {
      final current = runes[i];
      if (_isLatinOrDigit(current)) {
        hasStrong = true;
        run.add(current);
        i++;
        continue;
      }
      if (_isConnector(current) &&
          i + 1 < runes.length &&
          _isStrong(runes[i + 1])) {
        run.add(current);
        i++;
        continue;
      }
      if (current == 0x20 &&
          i + 1 < runes.length &&
          _isStrong(runes[i + 1]) &&
          run.isNotEmpty &&
          _isStrong(run.last)) {
        run.add(current);
        i++;
        continue;
      }
      break;
    }
    if (!hasStrong || run.isEmpty) {
      // Nothing to isolate here (a lone dash in a divider, say): emit the
      // character as it is and move on, so the scan always advances.
      out.add(runes[i]);
      i++;
      continue;
    }
    out
      ..add(_lri)
      ..addAll(run)
      ..add(_pdi);
  }
  return String.fromCharCodes(out);
}
