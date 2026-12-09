import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../features/floor/domain/models.dart';
import '../../../features/sale/controllers/sale_controller.dart';
import '../../../features/sale/ui/main_view.dart';
import '../../theme/tokens.dart';
import '../../ui/admin_dialogs.dart';
import '../../ui/widgets.dart';
import '../sync_service.dart';
import 'sync_providers.dart';

Future<void> showRefusals(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const RefusalsSheet(),
    );

class RefusalsSheet extends ConsumerStatefulWidget {
  const RefusalsSheet({super.key});

  @override
  ConsumerState<RefusalsSheet> createState() => _RefusalsSheetState();
}

class _RefusalsSheetState extends ConsumerState<RefusalsSheet> {
  List<Refusal>? _items;
  String? _busy;

  SyncService get _sync => ref.read(servicesProvider).sync;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final items = await _sync.refusedItems();
    if (mounted) setState(() => _items = items);
  }

  Future<void> _act(String uuid, Future<void> Function() action) async {
    setState(() => _busy = uuid);
    await action();
    await ref.read(syncSnapshotProvider.notifier).flush();
    await _reload();
    if (mounted) setState(() => _busy = null);
  }

  Future<void> _pickTable(Refusal item) async {
    final sale = ref.read(saleProvider.notifier);
    if (ref.read(saleProvider).tables.isEmpty) await sale.refreshTables();
    if (!mounted) return;
    final picked = await showDialog<dynamic>(
      context: context,
      builder: (_) => TablePicker(tables: ref.read(saleProvider).tables),
    );
    if (picked is! PosTable) return;
    await _act(item.uuid, () => _sync.setOfflineTable(item.uuid, picked.id));
  }

  Future<void> _review(Refusal item) async {
    final confirmed = await askConfirm(
      context,
      title: 'تمت مراجعة ${item.label}',
      message: 'لن تُرسل هذه العملية إلى السيرفر بعد الآن، وتبقى محفوظة على الجهاز للرجوع إليها. '
          'استخدم هذا فقط بعد التأكد من أنها سُجّلت يدويًا أو أنها مكررة.',
      confirmLabel: 'تمت المراجعة',
    );
    if (confirmed) await _act(item.uuid, () => _sync.markReviewed(item.uuid));
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final items = _items;
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        color: p.panel,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(R.panel)),
        border: Border.all(color: p.w06),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('عمليات رفضها السيرفر', style: T.h3.copyWith(color: p.t1)),
          const SizedBox(height: 2),
          Text(
            'كل عملية محفوظة على الجهاز بتفاصيلها. صحّح السبب وأعد الإرسال، أو علّمها كمراجَعة إن سُجّلت بطريقة أخرى.',
            style: T.tiny.copyWith(color: p.t4, fontSize: 11),
          ),
          const SizedBox(height: 12),
          if (items == null)
            const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()))
          else if (items.isEmpty)
            Text('لا توجد عمليات مرفوضة.', style: T.small.copyWith(color: p.t4))
          else
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [for (final item in items) _row(p, item)],
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(Palette p, Refusal item) {
    final busy = _busy == item.uuid;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: CardBox(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.label, style: T.small.copyWith(color: p.t1, fontSize: 12.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(item.reason, style: T.tiny.copyWith(color: p.t3, fontSize: 11, height: 1.4)),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (item.needsTable)
              SoftButton(
                label: 'اختر طاولة',
                icon: Icons.table_restaurant_outlined,
                height: 38,
                fontSize: 12,
                onTap: busy ? null : () => _pickTable(item),
              )
            else
              SoftButton(
                label: busy ? 'جارٍ الإرسال…' : 'إعادة الإرسال',
                height: 38,
                fontSize: 12,
                onTap: busy ? null : () => _act(item.uuid, () => _sync.retryOne(item.uuid)),
              ),
            const SizedBox(width: 6),
            GhostButton(label: 'تمت المراجعة', height: 38, onTap: busy ? null : () => _review(item)),
          ],
        ),
      ),
    );
  }
}

// SUMMARY
// Sheet listing every order, payment, kitchen ticket or drawer move the server refused, with the
// server's reason, and lets the cashier resend one, give a dine-in order its missing table, or mark
// one as reviewed so it stops being sent while staying on the device.
