import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/features/license/domain/license_models.dart';

void main() {
  VerifiedLicense license(Map<String, dynamic> json) => VerifiedLicense(snapshot: LicenseSnapshot.fromJson(json));

  test('a suspended restaurant is told to contact support, not to renew', () {
    expect(license({'state': 'locked', 'locked_reason': 'account_suspended'}).blockReason, accountSuspendedReason);
  });

  test('an expired plan asks for renewal', () {
    final reason = license({'state': 'locked', 'locked_reason': 'plan_expired'}).blockReason;
    expect(reason, isNotNull);
    expect(reason, isNot(accountSuspendedReason));
  });

  test('an active plan sells', () {
    expect(license({'state': 'active'}).blockReason, isNull);
  });
}

// SUMMARY
// Checks the reason the till shows when the server locks the restaurant: suspension, expired plan,
// or none for an active plan.
