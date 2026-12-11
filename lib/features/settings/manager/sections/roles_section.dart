import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/admin_dialogs.dart';
import '../../../../core/ui/widgets.dart';
import '../../../staff/data/local_roles_repository.dart';
import '../../../staff/data/staff_repository.dart';
import '../../../staff/domain/models.dart';

/// الأدوار من جدول الجهاز، مع ما لم يُرفع بعد وآخر رفض.
typedef LocalRoles = ({List<StaffRole> roles, int pending, String? error});

final localRolesProvider = FutureProvider.autoDispose<LocalRoles>((ref) async {
  final services = ref.read(servicesProvider);
  final local = LocalRolesRepository(services.db, services.api);
  try {
    final roles = await local.load();
    return (roles: roles, pending: await local.pendingCount(), error: await local.lastError());
  } catch (_) {
    final roles = await StaffRepository(services.api).roles();
    return (roles: roles, pending: 0, error: null);
  }
});

class RolesSection extends ConsumerWidget {
  const RolesSection({super.key});

  Future<void> _run(WidgetRef ref, Future<void> Function(LocalRolesRepository repo) call) async {
    final services = ref.read(servicesProvider);
    final notice = ref.read(noticeProvider.notifier);
    try {
      await call(LocalRolesRepository(services.db, services.api));
      notice.show('تم الحفظ على الجهاز.', isSuccess: true);
    } catch (error) {
      notice.show('تعذّر الحفظ: $error', isError: true);
    }
    ref.invalidate(localRolesProvider);
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, [StaffRole? role]) async {
    final name = await showDialog<String>(
      context: context,
      builder: (context) => _RoleDialog(initial: role?.name ?? ''),
    );
    if (name == null || name.trim().isEmpty) return;
    await _run(ref, (repo) => repo.save(id: role?.id, name: name.trim()));
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, StaffRole role) async {
    final confirmed = await askConfirm(
      context,
      title: 'حذف ${role.name}',
      message: 'لا يمكن حذف دور مرتبط بموظفين.',
    );
    if (!confirmed) return;
    await _run(ref, (repo) => repo.delete(role.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(localRolesProvider);
    return data.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => EmptyState(message: 'تعذّر تحميل الأدوار: $error'),
      data: (value) => RolesView(
        roles: value.roles,
        pending: value.pending,
        syncError: value.error,
        onAdd: () => _edit(context, ref),
        onEdit: (role) => _edit(context, ref, role),
        onDelete: (role) => _delete(context, ref, role),
      ),
    );
  }
}

class RolesView extends StatelessWidget {
  const RolesView({
    super.key,
    required this.roles,
    this.pending = 0,
    this.syncError,
    this.onAdd,
    this.onEdit,
    this.onDelete,
  });

  final List<StaffRole> roles;
  final int pending;
  final String? syncError;
  final VoidCallback? onAdd;
  final ValueChanged<StaffRole>? onEdit;
  final ValueChanged<StaffRole>? onDelete;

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
              if (pending > 0 || syncError != null) ...[
                CardBox(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  child: Row(
                    children: [
                      StatusPill(
                        label: syncError != null ? 'لم تُزامن' : 'بانتظار المزامنة',
                        tone: syncError != null ? PillTone.bad : PillTone.warn,
                        dot: true,
                        height: 22,
                        fontSize: 10.5,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          syncError != null
                              ? 'محفوظة على هذا الجهاز. رفض السيرفر: $syncError'
                              : '$pending تغيير محفوظ على هذا الجهاز ولم يُرفع بعد.',
                          style: T.small.copyWith(color: p.t3),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              CardBox(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text('الأدوار', style: T.label.copyWith(color: p.t1)),
                        const SizedBox(width: 8),
                        StatusPill(
                          label: '${roles.length}',
                          tone: PillTone.neutral,
                          height: 22,
                          fontSize: 10.5,
                        ),
                        const Spacer(),
                        if (onAdd != null)
                          SoftButton(
                            label: 'دور جديد',
                            icon: Icons.add,
                            height: 36,
                            fontSize: 13,
                            onTap: onAdd,
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (roles.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: EmptyState(message: 'لا توجد أدوار بعد. أضف دورًا لتربط به الموظفين.'),
                      ),
                    for (final role in roles)
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          border: role == roles.last
                              ? null
                              : Border(bottom: BorderSide(color: p.w06)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(role.name, style: T.small.copyWith(color: p.t1)),
                                  const SizedBox(height: 2),
                                  Text(
                                    role.permissions.isEmpty
                                        ? 'بلا صلاحيات محددة'
                                        : '${role.permissions.length} صلاحية',
                                    style: T.tiny.copyWith(color: p.t5, fontSize: 10.5),
                                  ),
                                ],
                              ),
                            ),
                            if (role.usersCount > 0)
                              StatusPill(
                                label: '${role.usersCount} موظف',
                                tone: PillTone.neutral,
                                height: 21,
                                fontSize: 10,
                              ),
                            if (onEdit != null)
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: Icon(Icons.edit_outlined, size: 17, color: p.t3),
                                onPressed: () => onEdit!(role),
                              ),
                            if (onDelete != null)
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                icon: Icon(Icons.delete_outline, size: 17, color: p.t3),
                                onPressed: () => onDelete!(role),
                              ),
                          ],
                        ),
                      ),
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
                        'اسم الدور يُعدّل هنا ويُحفظ على الجهاز أولًا. صلاحيات الدور تُحدّد من لوحة التحكم.',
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

class _RoleDialog extends StatefulWidget {
  const _RoleDialog({required this.initial});

  final String initial;

  @override
  State<_RoleDialog> createState() => _RoleDialogState();
}

class _RoleDialogState extends State<_RoleDialog> {
  late final TextEditingController _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('الدور'),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [PosField(label: 'اسم الدور', controller: _name)],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
        TextButton(onPressed: () => Navigator.pop(context, _name.text), child: const Text('حفظ')),
      ],
    );
  }
}
