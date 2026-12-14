import 'package:flutter/material.dart';

import '../../../core/api/api_client.dart';
import '../../../core/db/database.dart';
import '../../../core/db/database_platform_io.dart'
    if (dart.library.js_interop) '../../../core/db/database_platform_web.dart'
    as platform;
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../catalog/data/local_menu.dart';
import '../../catalog/domain/models.dart';

/// إثبات مسار المنيو المحلي: نفس الجداول ونفس المستودع اللي شاشة المنيو
/// بتستخدمه، بس بلا سيرفر (العنوان على منفذ مقفول). القسم والصنف بيتكتبوا
/// على قاعدة الجهاز ويدخلوا الطابور، وقارئ ثاني بيفتح نفس الملف بيلاقيهم.
class MenuProofScreen extends StatefulWidget {
  const MenuProofScreen({super.key, required this.mode});

  /// edit: يضيف قسمًا وصنفًا. read: يقرأ فقط.
  final String mode;

  @override
  State<MenuProofScreen> createState() => _MenuProofScreenState();
}

class _MenuProofScreenState extends State<MenuProofScreen> {
  List<ItemCategory> _categories = const [];
  List<MenuItem> _items = const [];
  int _pending = 0;
  String? _error;
  String _log = 'جارٍ الفتح…';

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    final log = <String>[];
    try {
      final db = PosDatabase(platform.openPlatformDatabase());
      final api = ApiClient(baseUrl: 'http://127.0.0.1:9');
      final menu = LocalMenu(db, api);
      final before = await menu.load();
      log.add('قبل: ${before.categories.length} قسم / ${before.items.length} صنف');

      if (widget.mode == 'edit') {
        final category = await menu.createCategory(name: 'المشروبات الساخنة', sortOrder: 1);
        final categoryId = category['id'] as int;
        await menu.createItem(
          name: 'شاي بالنعناع',
          price: 25,
          menuId: 1,
          categoryId: categoryId,
          description: 'كوب كبير',
        );
        await menu.createItem(
          name: 'قهوة تركي',
          price: 30,
          menuId: 1,
          categoryId: categoryId,
        );
        log.add('أُضيف قسم + صنفان والسيرفر مقفول');
      }

      final after = await menu.load();
      final pending = await menu.pendingCount();
      final error = await menu.lastError();
      log.add('بعد: ${after.categories.map((c) => c.name).join(' / ')}');
      log.add('أصناف: ${after.items.map((i) => i.name).join(' / ')}');
      log.add('في الطابور: $pending');
      if (!mounted) return;
      setState(() {
        _categories = after.categories;
        _items = after.items;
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
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      'المنيو',
                      style: TextStyle(
                        fontFamily: T.family, fontFamilyFallback: T.fallback,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                    const Spacer(),
                    StatusPill(
                      label: _pending == 0 ? 'متزامن' : '$_pending في الانتظار',
                      tone: _pending == 0 ? PillTone.good : PillTone.warn,
                      dot: true,
                    ),
                  ],
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  StatusPill(label: _error!, tone: PillTone.bad),
                ],
                const SizedBox(height: 12),
                for (final category in _categories) ...[
                  CardBox(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          category.name,
                          style: TextStyle(
                            fontFamily: T.family, fontFamilyFallback: T.fallback,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final item in _items.where(
                          (i) => i.categoryId == category.id,
                        ))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.name,
                                    style: TextStyle(
                                      fontFamily: T.family, fontFamilyFallback: T.fallback,
                                      fontSize: 13,
                                      color: Theme.of(context).colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                Text(
                                  Money(item.prices[0]?.minor ?? 0).format(),
                                  style: TextStyle(
                                    fontFamily: T.family, fontFamilyFallback: T.fallback,
                                    fontSize: 13,
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
