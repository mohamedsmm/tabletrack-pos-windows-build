import '../../../core/money.dart';

/// Body for `POST /pos/cash-register/sessions/open`.
///
/// The server requires the register the drawer belongs to (`cash_register_id`)
/// and takes the drawer count in the same shape it takes it on close, as a list
/// of `{denomination_id, count}`. The `denominations` map this used to send was
/// ignored by the server, so both ends now speak one shape.
Map<String, dynamic> openSessionPayload({
  required Money openingBalance,
  required String uuid,
  int cashRegisterId = 0,
  Map<int, int> counts = const {},
  DateTime? openedAt,
}) => {
  'opening_float': openingBalance.toApi(),
  'cash_register_id': cashRegisterId,
  'denominations': [
    for (final entry in counts.entries)
      if (entry.value > 0) {'denomination_id': entry.key, 'count': entry.value},
  ],
  // One uuid per attempt, kept by the caller so a retry cannot open a second
  // shift for the same action.
  'uuid': uuid,
  // A shift opened offline reaches the server later; it keeps its real time.
  if (openedAt != null) 'opened_at': openedAt.toUtc().toIso8601String(),
};

/// Body for `POST /pos/cash-register/sessions/{id}/close`.
Map<String, dynamic> closeSessionPayload({
  required Money countedCash,
  required String uuid,
  Map<int, int> counts = const {},
  String? note,
  Money? expectedCash,
  DateTime? closedAt,
}) => {
  'counted_cash': countedCash.toApi(),
  // The server takes the drawer count per denomination id.
  'denomination_counts': [
    for (final entry in counts.entries)
      if (entry.value > 0) {'denomination_id': entry.key, 'count': entry.value},
  ],
  if (note != null && note.isNotEmpty) 'closing_note': note,
  // The server computes expected_cash itself and ignores ours; ours goes as
  // client_expected_cash so the two can be compared in the record.
  if (expectedCash != null) 'client_expected_cash': expectedCash.toApi(),
  'uuid': uuid,
  if (closedAt != null) 'closed_at': closedAt.toUtc().toIso8601String(),
};
