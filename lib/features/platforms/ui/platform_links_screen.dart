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
              about: 'منصة توصيل مصرية للمطاعم والبقالة والصيدليات. تصل طلبات التوصيل والاستلام، ويوصّلها مندوب تويستا أو مندوب المطعم حسب إعداد المتجر.',
              logo: const _Logo(asset: 'assets/platforms/twista.png'),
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
          const SizedBox(height: 20),
          Text('قريبًا', style: T.h3.copyWith(color: p.t2)),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, box) {
              final columns = box.maxWidth >= 760 ? 3 : 1;
              final width = (box.maxWidth - 12 * (columns - 1)) / columns;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final soon in _soon) SizedBox(width: width, child: soon),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

const _soon = [
  _ProviderCard(
    name: 'طلبات',
    about: 'منصة توصيل طعام وبقالة تعمل في عدد من دول الشرق الأوسط، منها مصر.',
    logo: _Logo(letter: 'ط', color: Color(0xFFFF5A00)),
  ),
  _ProviderCard(
    name: 'مرسول',
    about: 'تطبيق سعودي لتوصيل الطلبات عبر مناديب مستقلين.',
    logo: _Logo(letter: 'م', color: Color(0xFF00A859)),
  ),
  _ProviderCard(
    name: 'جاهز',
    about: 'تطبيق سعودي لتوصيل الطعام من المطاعم.',
    logo: _Logo(letter: 'ج', color: Color(0xFFE31E24)),
  ),
];

// A platform's official logo file goes in assets/platforms/ and replaces its letter badge.
class _Logo extends StatelessWidget {
  const _Logo({this.asset, this.letter, this.color});

  final String? asset;
  final String? letter;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 52,
        height: 52,
        child: asset != null
            ? Image.asset(asset!, fit: BoxFit.cover)
            : ColoredBox(
                color: color!,
                child: Center(
                  child: Text(letter!, style: T.h2.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                ),
              ),
      ),
    );
  }
}

class _ProviderCard extends StatelessWidget {
  const _ProviderCard({
    required this.name,
    required this.about,
    required this.logo,
    this.link,
    this.onLink,
    this.onItems,
    this.onStoreActive,
    this.onUnlink,
  });

  final String name;
  final String about;
  final Widget logo;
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              logo,
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: T.h3.copyWith(color: p.t1)),
                    const SizedBox(height: 4),
                    Text(about, style: T.small.copyWith(color: p.t4, height: 1.5)),
                  ],
                ),
              ),
              const SizedBox(width: 10),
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
            Row(
              children: [
                Expanded(child: SoftButton(label: 'ربط الأصناف', icon: Icons.link, height: 40, onTap: onItems)),
                const SizedBox(width: 8),
                Expanded(
                  child: SoftButton(label: 'إغلاق المتجر مؤقتًا', icon: Icons.pause, height: 40, onTap: () => onStoreActive?.call(false)),
                ),
                const SizedBox(width: 8),
                Expanded(child: SoftButton(label: 'فتح المتجر', icon: Icons.play_arrow, height: 40, onTap: () => onStoreActive?.call(true))),
                const SizedBox(width: 8),
                Expanded(child: GhostButton(label: 'فك الربط', height: 40, onTap: onUnlink)),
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
// «ربط التطبيقات» page: each delivery platform with its logo and a short note about the company. Twista links with a
// code and then shows the linked store, who delivers and the last order, with item linking, store open or close and
// unlink; Talabat, Mrsool and Jahez are listed as coming soon.
