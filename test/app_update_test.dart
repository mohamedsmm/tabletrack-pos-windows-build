import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/features/app_update/data/app_updater.dart';

void main() {
  test('a later build is newer, the same or an older one is not', () {
    expect(isNewerVersion('1.0.125', '1.0.124'), isTrue);
    expect(isNewerVersion('1.1.0', '1.0.999'), isTrue);
    expect(isNewerVersion('1.0.124', '1.0.124'), isFalse);
    expect(isNewerVersion('1.0.99', '1.0.124'), isFalse);
    expect(isNewerVersion('1.0.0.1', '1.0.0'), isTrue);
  });
}

// SUMMARY
// Checks the version comparison the updater uses to decide whether a published release is newer.
