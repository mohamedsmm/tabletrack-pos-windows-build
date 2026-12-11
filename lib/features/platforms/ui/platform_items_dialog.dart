import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/admin_dialogs.dart';
import '../../../core/ui/widgets.dart';
import '../../catalog/domain/models.dart';
import '../controllers/providers.dart';
import '../domain/models.dart';

class PlatformItemsDialog extends ConsumerWidget {
  const PlatformItemsDialog({super.key, required this.link});

  final PlatformLink link;

  Future<void> _run(WidgetRef ref, Future<void> Function() call) async {
    try {
      await call();
    } on ApiException catch (error) {
      ref.read(noticeProvider.notifier).show(error.displayMessage, isError: true);
    }
    ref.invalidate(platformItemsProvider(link.id));
    ref.invalidate(platformOrdersProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final items = ref.watch(platformItemsProvider(link.id));
    final menu = ref.watch(mappableMenuItemsProvider).value ?? const <MenuItem>[];
    final repo = ref.read(platformsRepositoryProvider);
    final list = items.value ?? const <PlatformItem>[];
    final mapped = list.where((item) => item.menuItemId != null).length;
    return AdminDialog(
      title: 'ربط أصناف ${link.providerName}',
      actionLabel: 'إغلاق',
      width: 760,
      onAction: () => Navigator.of(context).pop(),
      child: SizedBox(
        height: 480,
        child: items.when(
          loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          error: (error, _) => EmptyState(message: cashierMessage(error), icon: Icons.wifi_off),
          data: (_) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '$mapped من ${list.length} مربوطة · لا يُقبل طلب فيه صنف غير مربوط.',
                style: T.small.copyWith(color: p.t3),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: ListView.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, _) => Divider(height: 1, color: p.w06),
                  itemBuilder: (_, index) {
                    final item = list[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.name, style: T.small.copyWith(color: p.t1)),
                                MoneyText(item.price, style: T.tiny.copyWith(color: p.t4)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButton<int?>(
                              isExpanded: true,
                              value: menu.any((m) => m.id == item.menuItemId) ? item.menuItemId : null,
                              hint: Text('— اختر صنفًا —', style: T.small.copyWith(color: p.bad)),
                              items: [
                                const DropdownMenuItem<int?>(value: null, child: Text('بدون ربط')),
                                for (final menuItem in menu)
                                  DropdownMenuItem<int?>(value: menuItem.id, child: Text(menuItem.name)),
                              ],
                              onChanged: (menuItemId) => _run(
                                ref,
                                () => repo.mapItem(link.id, item.remoteId, name: item.name, menuItemId: menuItemId),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text('متاح', style: T.tiny.copyWith(color: p.t4)),
                          const SizedBox(width: 6),
                          PosSwitch(
                            value: item.available,
                            onChanged: (available) =>
                                _run(ref, () => repo.setItemAvailable(link.id, item.remoteId, available)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// SUMMARY
// Item linking for a platform store: lists the platform's items with their price, links each to a menu item of the
// till, and marks an item available or sold out on the platform.
