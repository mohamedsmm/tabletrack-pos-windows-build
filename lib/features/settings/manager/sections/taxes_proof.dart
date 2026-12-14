import 'package:flutter/material.dart';

import '../../../../core/api/api_client.dart';
import '../../../../core/db/database.dart';
import '../../../../core/db/database_platform_io.dart'
    if (dart.library.js_interop) '../../../../core/db/database_platform_web.dart'
    as platform;
import '../../../taxes/data/local_taxes_repository.dart';
import '../../../taxes/domain/models.dart';
import 'taxes_section.dart';

/// إثبات الحفظ المحلي: نفس الجداول ونفس المستودع اللي الشاشة بتستخدمه،
/// بس بلا سيرفر خالص (العنوان على منفذ مقفول). التعديل بيتكتب على قاعدة
/// الجهاز، وقارئ ثاني بيفتح نفس الملف بعد ما التطبيق يتقفل بيلاقيه موجود.
class TaxesProofScreen extends StatefulWidget {
  const TaxesProofScreen({super.key, required this.mode});

  /// edit: يعدّل ويحفظ. read: يقرأ فقط.
  final String mode;

  @override
  State<TaxesProofScreen> createState() => _TaxesProofScreenState();
}

class _TaxesProofScreenState extends State<TaxesProofScreen> {
  TaxSettings _settings = TaxSettings.none;
  int _pending = 0;
  String? _error;
  String _log = 'جارٍ الفتح…';

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    final db = PosDatabase(platform.openPlatformDatabase());
    final api = ApiClient(baseUrl: 'http://127.0.0.1:9');
    final repo = LocalTaxesRepository(db, api);
    final log = <String>[];
    try {
      final before = await repo.load();
      log.add('قبل: ${before.taxes.map((t) => '${t.name} ${t.percent}%').join(' / ')}');
      if (widget.mode == 'edit') {
        if (before.taxes.isEmpty) {
          await repo.saveTax(name: 'ضريبة القيمة المضافة', percent: 14);
          await repo.saveTax(name: 'خدمة', percent: 12);
          await repo.updateSettings(inclusive: true, mode: 'line');
          log.add('أُضيفت ضريبتان (14% و12%) وطريقة الحساب صارت داخل السعر');
        } else {
          final first = before.taxes.first;
          await repo.saveTax(id: first.id, name: first.name, percent: first.percent + 1);
          log.add('تعديل: ${first.name} من ${first.percent}% إلى ${first.percent + 1}%');
        }
      }
      final after = await repo.load();
      final pending = await repo.pendingCount();
      final error = await repo.lastError();
      log.add('بعد: ${after.taxes.map((t) => '${t.name} ${t.percent}%').join(' / ')}');
      log.add('في الطابور: $pending');
      if (!mounted) return;
      setState(() {
        _settings = after;
        _pending = pending;
        _error = error;
        _log = log.join('\n');
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _log = 'فشل: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          color: const Color(0xFF111827),
          child: Text(
            _log,
            style: const TextStyle(color: Colors.white, fontSize: 11, height: 1.4),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: TaxesSectionView(
              settings: _settings,
              pending: _pending,
              syncError: _error,
              onMode: (_) {},
              onInclusive: (_) {},
              onChargesInBase: (_) {},
              onAddTax: () {},
              onEditTax: (_) {},
              onDeleteTax: (_) {},
            ),
          ),
        ),
      ],
    );
  }
}
