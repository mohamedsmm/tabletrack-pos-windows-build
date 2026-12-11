import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/admin_dialogs.dart';
import '../../../core/ui/widgets.dart';
import '../controllers/providers.dart';
import '../domain/models.dart';
import 'platform_items_dialog.dart';

class PlatformLinksScreen extends ConsumerWidget {
  const PlatformLinksScreen({super.key});

  Future<void> _run(WidgetRef ref, Future<void> Function() call, String done) async {
    final notice = ref.read(noticeProvider.notifier);
    try {
      await call();
      notice.show(done, isSuccess: true);
    } on ApiException catch (error) {
      notice.show(error.displayMessage, isError: true);
    }
    ref.invalidate(platformLinksProvider);
  }

  Future<void> _link(BuildContext context, WidgetRef ref) async {
    final code = await askText(context, title: 'ربط تويستا', label: 'كود الربط من لوحة المتجر على تويستا');
    if (code == null || code.trim().isEmpty) return;
    await _run(ref, () => ref.read(platformsRepositoryProvider).link(code), 'تم ربط تويستا.');
  }

  Future<void> _unlink(BuildContext context, WidgetRef ref, PlatformLink link) async {
    final confirmed = await askConfirm(
      context,
      title: 'فك ربط ${link.providerName}',
      message: 'لن تصل طلبات ${link.providerName} إلى الكاشير بعد الآن. يمكن الربط مرة أخرى بكود جديد.',
      confirmLabel: 'فك الربط',
    );
    if (!confirmed) return;
    await _run(ref, () => ref.read(platformsRepositoryProvider).unlink(link.id), 'تم فك الربط.');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final links = ref.watch(platformLinksProvider);
    final twista = links.value?.where((link) => link.provider == 'twista' && link.isActive).firstOrNull;
    return Panel(
      child: ListView(
        children: [
          Text('ربط التطبيقات', style: T.h1.copyWith(color: p.t1)),
          const SizedBox(height: 4),
          Text(
            'اربط المطعم بتطبيقات التوصيل، فتصل طلباتها إلى الكاشير وتتحدّث حالتها عندهم.',
            style: T.small.copyWith(color: p.t4),
          ),
          const SizedBox(height: 16),
          if (links.isLoading && !links.hasValue) const Center(child: CircularProgressIndicator(strokeWidth: 2)),
          if (links.hasError && !links.hasValue) EmptyState(message: cashierMessage(links.error), icon: Icons.wifi_off),
          if (links.hasValue)
            _ProviderCard(
              name: 'تويستا',
              about: 'طلبات التوصيل والاستلام · التوصيل بمندوب تويستا أو مندوب المطعم حسب إعداد المتجر',
              link: twista,
              onLink: () => _link(context, ref),
              onItems: twista == null
                  ? null
                  : () => showDialog<void>(context: context, builder: (_) => PlatformItemsDialog(link: twista)),
              onStoreActive: twista == null
                  ? null
                  : (active) => _run(
                        ref,
                        () => ref.read(platformsRepositoryProvider).setStoreActive(twista.id, active),
                        active ? 'المتجر مفتوح على تويستا.' : 'المتجر مغلق على تويستا.',
                      ),
              onUnlink: twista == null ? null : () => _unlink(context, ref, twista),
            ),
          const SizedBox(height: 12),
          const _ProviderCard(name: 'طلبات', about: 'قريبًا'),
        ],
      ),
    );
  }
}

class _ProviderCard extends StatelessWidget {
  const _ProviderCard({
    required this.name,
    required this.about,
    this.link,
    this.onLink,
    this.onItems,
    this.onStoreActive,
    this.onUnlink,
  });

  final String name;
  final String about;
  final PlatformLink? link;
  final VoidCallback? onLink;
  final VoidCallback? onItems;
  final ValueChanged<bool>? onStoreActive;
  final VoidCallback? onUnlink;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final linked = link != null;
    final lastOrder = link?.lastReceivedAt;
    return CardBox(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: T.h3.copyWith(color: p.t1)),
                    const SizedBox(height: 2),
                    Text(about, style: T.small.copyWith(color: p.t4)),
                  ],
                ),
              ),
              StatusPill(
                label: linked ? 'مربوط' : (onLink == null ? 'قريبًا' : 'غير مربوط'),
                tone: linked ? PillTone.good : PillTone.neutral,
                dot: linked,
              ),
            ],
          ),
          if (linked) ...[
            const SizedBox(height: 12),
            Text(
              '${link!.storeName} · ${link!.storeDelivers ? 'المتجر يوصّل بمندوبه' : 'التوصيل بمندوب تويستا'}',
              style: T.small.copyWith(color: p.t2),
            ),
            const SizedBox(height: 4),
            Text(
              lastOrder == null ? 'لم يصل طلب بعد' : 'آخر طلب وصل: ${_ago(lastOrder)}',
              style: T.small.copyWith(color: p.t4),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SoftButton(label: 'ربط الأصناف', icon: Icons.link, height: 40, onTap: onItems),
                SoftButton(label: 'إغلاق المتجر مؤقتًا', icon: Icons.pause, height: 40, onTap: () => onStoreActive?.call(false)),
                SoftButton(label: 'فتح المتجر', icon: Icons.play_arrow, height: 40, onTap: () => onStoreActive?.call(true)),
                GhostButton(label: 'فك الربط', height: 40, onTap: onUnlink),
              ],
            ),
          ] else if (onLink != null) ...[
            const SizedBox(height: 12),
            Text(
              'من لوحة المتجر على تويستا: إعدادات المتجر ← الربط مع الكاشير ← إنشاء كود. الكود صالح 10 دقائق.',
              style: T.small.copyWith(color: p.t3, height: 1.6),
            ),
            const SizedBox(height: 12),
            PrimaryButton(label: 'ربط بكود', icon: Icons.link, height: 48, onTap: onLink),
          ],
        ],
      ),
    );
  }

  String _ago(DateTime time) {
    final minutes = DateTime.now().difference(time).inMinutes;
    if (minutes < 1) return 'الآن';
    if (minutes < 60) return 'منذ $minutes د';
    if (minutes < 1440) return 'منذ ${minutes ~/ 60} س';
    return 'منذ ${minutes ~/ 1440} يوم';
  }
}

// SUMMARY
// «ربط التطبيقات» page: links the branch to its Twista store with a code, shows the linked store, who delivers and
// when the last order came, and opens item linking, closes or opens the store on Twista, or unlinks it.
