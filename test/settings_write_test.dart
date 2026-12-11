// Proves the settings sections' write path against tool/stub/settings_stub.py:
// read, write through the repository, read again and see the value come back.
// Run the stub first:  python3 tool/stub/settings_stub.py
import 'package:flutter_test/flutter_test.dart';
import 'package:tabletrack_pos/core/api/api_client.dart';
import 'package:tabletrack_pos/features/taxes/data/taxes_repository.dart';

const _base = 'http://127.0.0.1:8777';

void main() {
  test('tax settings round trip persists through the documented routes', () async {
    final repo = TaxesRepository(ApiClient(baseUrl: _base));

    final before = await repo.settings();
    expect(before.taxes.length, 1);

    await repo.updateSettings(inclusive: true, chargesInBase: false);
    await repo.save(name: 'Service tax', percent: 12);

    final after = await repo.settings();
    expect(after.inclusive, isTrue);
    expect(after.chargesInBase, isFalse);
    expect(after.taxes.length, 2);
    expect(after.taxes.last.name, 'Service tax');
    expect(after.taxes.last.percent, 12);

    await repo.delete(after.taxes.last.id);
    final finalState = await repo.settings();
    expect(finalState.taxes.length, 1);
  });
}
