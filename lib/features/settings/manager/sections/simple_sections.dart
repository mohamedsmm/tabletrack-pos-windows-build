import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/db/database.dart';
import '../../../../core/db/kv_cache.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/widgets.dart';
import '../../../license/controllers/packages_controller.dart';
import '../../../restaurant/data/branch_switcher.dart';
import '../../../receipt/data/local_receipt_settings.dart';
import '../../../restaurant/data/local_restaurant_profile.dart';
import '../../../settings/ui/database_backup_card.dart';

/// اسم المطعم من جدول الجهاز، مع ما لم يُرفع بعد.
typedef LocalProfile = ({String name, int pending, String? error});

final localProfileProvider = FutureProvider.autoDispose<LocalProfile>((ref) async {
  final services = ref.read(servicesProvider);
  final local = LocalRestaurantProfile(services.db, services.api);
  try {
    return (
      name: await local.loadName(),
      pending: await local.pendingCount(),
      error: await local.lastError(),
    );
  } catch (_) {
    return (name: ref.read(sessionProvider).restaurantName ?? '', pending: 0, error: null);
  }
});

/// ملف المطعم: what this installation belongs to. The name is edited here and
/// saved on the device first; the rest comes from the session the server filled.
class RestaurantSection extends ConsumerWidget {
  const RestaurantSection({super.key});

  Future<void> _rename(BuildContext context, WidgetRef ref, String current) async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _NameDialog(initial: current),
    );
    if (name == null || name.trim().isEmpty) return;
    final services = ref.read(servicesProvider);
    final notice = ref.read(noticeProvider.notifier);
    try {
      await LocalRestaurantProfile(services.db, services.api).saveName(name.trim());
      notice.show('تم الحفظ على الجهاز.', isSuccess: true);
    } catch (error) {
      notice.show('تعذّر الحفظ: $error', isError: true);
    }
    ref.invalidate(localProfileProvider);
  }

  Future<void> _switchBranch(BuildContext context, WidgetRef ref) async {
    final services = ref.read(servicesProvider);
    final notice = ref.read(noticeProvider.notifier);
    final switcher = BranchSwitcher(services.api, services.sync);
    final blocked = await switcher.blocker();
    if (blocked != null) {
      notice.show(blocked, isError: true);
      return;
    }
    final List<BranchChoice> branches;
    try {
      branches = await switcher.branches();
    } catch (error) {
      notice.show(readableError(error), isError: true);
      return;
    }
    if (!context.mounted) return;
    final session = ref.read(sessionProvider);
    final chosen = await showDialog<BranchChoice>(
      context: context,
      builder: (context) => _BranchDialog(branches: branches, currentId: session.branchId),
    );
    if (chosen == null || chosen.id == session.branchId) return;
    try {
      final branch = await switcher.switchTo(chosen);
      await ref.read(sessionProvider.notifier).update(session.copyWith(branchId: branch.id, branchName: branch.name));
      // The receipt copy is per branch: load the new branch's before the next bill prints.
      await LocalReceiptSettings(services.db, services.api, branchId: branch.id).load();
      // Every page holds the old branch's answers; starting over loads the new branch cleanly.
      await services.db.restartApp();
    } catch (error) {
      notice.show(readableError(error), isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final plan = ref.watch(packagesProvider).value;
    final profile = ref.watch(localProfileProvider).value;
    final name = (profile?.name.isNotEmpty ?? false)
        ? profile!.name
        : (session.restaurantName ?? '');
    return RestaurantProfileView(
      name: name,
      branchName: session.branchName ?? '—',
      restaurantId: '${session.restaurantId ?? '—'}',
      branchId: '${session.branchId ?? '—'}',
      currency: session.currency ?? 'ج.م',
      timezone: session.timezone ?? '—',
      language: session.language == 'ar' ? 'العربية' : session.language,
      planName: plan?.planName ?? 'غير معروفة',
      planState: plan?.stateLabel ?? '',
      roles: session.roles,
      pending: profile?.pending ?? 0,
      error: profile?.error,
      onEditName: () => _rename(context, ref, name),
      onChangeBranch: session.isRestaurantAdmin ? () => _switchBranch(context, ref) : null,
    );
  }
}

/// عرض الملف بلا حالة، عشان يتصوّر ويتشاف لوحده.
class RestaurantProfileView extends StatelessWidget {
  const RestaurantProfileView({
    super.key,
    required this.name,
    required this.branchName,
    required this.restaurantId,
    required this.branchId,
    required this.currency,
    required this.timezone,
    required this.language,
    required this.planName,
    required this.planState,
    required this.roles,
    this.pending = 0,
    this.error,
    this.onEditName,
    this.onChangeBranch,
  });

  final String name;
  final String branchName;
  final String restaurantId;
  final String branchId;
  final String currency;
  final String timezone;
  final String language;
  final String planName;
  final String planState;
  final List<String> roles;
  final int pending;
  final String? error;
  final VoidCallback? onEditName;
  final VoidCallback? onChangeBranch;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardBox(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                child: Column(
                  children: [
                    _EditableFact(
                      label: 'المطعم',
                      value: name.isEmpty ? '—' : name,
                      onEdit: onEditName ?? () {},
                      pending: pending,
                      error: error,
                    ),
                    if (onChangeBranch == null)
                      _Fact(label: 'الفرع', value: branchName)
                    else
                      _EditableFact(label: 'الفرع', value: branchName, onEdit: onChangeBranch!, icon: Icons.swap_horiz),
                    _Fact(label: 'رقم المطعم', value: restaurantId),
                    _Fact(label: 'رقم الفرع', value: branchId),
                    _Fact(label: 'العملة', value: currency),
                    _Fact(label: 'المنطقة الزمنية', value: timezone),
                    _Fact(label: 'لغة البرنامج', value: language, last: true),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              CardBox(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الباقة', style: T.label.copyWith(color: p.t1)),
                    const SizedBox(height: 8),
                    Text(planName, style: T.body.copyWith(color: p.t1)),
                    if (planState.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(planState, style: T.tiny.copyWith(color: p.t4, fontSize: 11)),
                    ],
                    if (roles.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final role in roles)
                            StatusPill(label: role, tone: PillTone.accent),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              CardBox(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: p.t4),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'اسم المطعم يُعدّل هنا ويُحفظ على الجهاز أولًا، والفروع والعملة من لوحة التحكم.',
                        style: T.small.copyWith(color: p.t4, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// النسخ الاحتياطي: the device database is the only copy of the orders taken
/// offline, so this section exists on its own and works with no server.
class BackupSection extends ConsumerWidget {
  const BackupSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final last = ref.watch(lastBackupProvider).value;
    return BackupView(last: last, card: const DatabaseBackupCard());
  }
}

/// عرض القسم بلا حالة، عشان يتصوّر لوحده.
class BackupView extends StatelessWidget {
  const BackupView({super.key, required this.card, this.last});

  final Widget card;
  final LastBackup? last;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final saved = last;
    return Align(
      alignment: AlignmentDirectional.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CardBox(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text('نسخة قاعدة البيانات', style: T.label.copyWith(color: p.t1)),
                        const Spacer(),
                        StatusPill(
                          label: saved == null ? 'لا توجد نسخة' : 'محفوظة على الجهاز',
                          tone: saved == null ? PillTone.warn : PillTone.good,
                          dot: true,
                          height: 22,
                          fontSize: 10.5,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      saved == null
                          ? 'لم تُؤخذ نسخة من قاعدة الجهاز بعد. خذ نسخة قبل أي تحديث للبرنامج.'
                          : 'آخر نسخة: ${_stamp(saved.at)}',
                      style: T.small.copyWith(color: p.t4, fontSize: 12),
                    ),
                    if (saved != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        saved.path,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                        style: T.tiny.copyWith(color: p.t5, fontSize: 10.5),
                      ),
                    ],
                    const SizedBox(height: 12),
                    card,
                  ],
                ),
              ),
              const SizedBox(height: 12),
              CardBox(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: p.t4),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'النسخة تُحفظ على الجهاز وتُسترجع منه بدون إنترنت. النسخ على السيرفر والتصدير والاستيراد تتم من لوحة التحكم.',
                        style: T.small.copyWith(color: p.t4, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

typedef LastBackup = ({String path, DateTime at});

/// آخر نسخة احتياطية كما سُجلت على الجهاز.
final lastBackupProvider = FutureProvider.autoDispose<LastBackup?>((ref) async {
  final services = ref.read(servicesProvider);
  final saved = await KvCache(services.db).read('backup.last');
  if (saved is! Map) return null;
  final at = DateTime.tryParse('${saved['at'] ?? ''}');
  if (at == null) return null;
  return (path: '${saved['path'] ?? ''}', at: at);
});

String _stamp(DateTime at) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${at.year}-${two(at.month)}-${two(at.day)} ${two(at.hour)}:${two(at.minute)}';
}

/// عن البرنامج: the facts support asks for first.
class AboutSection extends ConsumerWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final session = ref.watch(sessionProvider);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CardBox(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Column(
              children: [
                _Fact(label: 'البرنامج', value: AppConfig.appName),
                _Fact(label: 'الإصدار', value: AppConfig.appVersion),
                _Fact(label: 'السيرفر', value: session.baseUrl ?? AppConfig.defaultBaseUrl),
                _Fact(label: 'رقم الجهاز', value: session.machinePublicId ?? '—'),
                _Fact(label: 'المستخدم', value: session.userName ?? '—'),
                _Fact(label: 'البريد', value: session.userEmail ?? '—', last: true),
              ],
            ),
          ),
          const SizedBox(height: 12),
          CardBox(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(
              children: [
                Icon(Icons.shield_outlined, size: 18, color: p.t4),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'الترخيص يُتحقق منه على الجهاز بدون إنترنت. عند وجود نسخة أحدث يعلمك البرنامج قبل التحديث.',
                    style: T.small.copyWith(color: p.t4, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value, this.last = false});

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: p.w06)),
      ),
      child: Row(
        children: [
          Text(label, style: T.small.copyWith(color: p.t4, fontSize: 12.5)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: T.small.copyWith(color: p.t1, fontWeight: FontWeight.w500, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}

/// صف قابل للتعديل: القيمة على اليمين، وقلم يفتح التعديل، وعلامة لو فيه
/// تغيير محفوظ على الجهاز لم يُرفع.
class _EditableFact extends StatelessWidget {
  const _EditableFact({
    required this.label,
    required this.value,
    required this.onEdit,
    this.pending = 0,
    this.error,
    this.icon = Icons.edit_outlined,
  });

  final String label;
  final String value;
  final VoidCallback onEdit;
  final int pending;
  final String? error;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.w06))),
      child: Row(
        children: [
          Text(label, style: T.small.copyWith(color: p.t4, fontSize: 12.5)),
          const SizedBox(width: 8),
          if (pending > 0 || error != null)
            StatusPill(
              label: error != null ? 'لم تُزامن' : 'بانتظار المزامنة',
              tone: error != null ? PillTone.bad : PillTone.warn,
              dot: true,
              height: 21,
              fontSize: 10,
            ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: T.small.copyWith(color: p.t1, fontWeight: FontWeight.w500, fontSize: 12.5),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(icon, size: 16, color: p.t3),
            onPressed: onEdit,
          ),
        ],
      ),
    );
  }
}

class _BranchDialog extends StatelessWidget {
  const _BranchDialog({required this.branches, required this.currentId});

  final List<BranchChoice> branches;
  final int? currentId;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return AlertDialog(
      title: const Text('تغيير الفرع'),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'سيُعاد تشغيل البرنامج على الفرع المختار، ويُحمَّل منيو الفرع وإعداداته من جديد.',
              style: T.small.copyWith(color: p.t3),
            ),
            const SizedBox(height: 10),
            for (final branch in branches)
              ListTile(
                dense: true,
                title: Text(branch.name),
                trailing: branch.id == currentId ? Icon(Icons.check, size: 18, color: Palette.accent) : null,
                onTap: () => Navigator.of(context).pop(branch),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('إلغاء')),
      ],
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});

  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('اسم المطعم'),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [PosField(label: 'الاسم كما يظهر على الفاتورة', controller: _name)],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        TextButton(
          onPressed: () => Navigator.pop(context, _name.text),
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}
