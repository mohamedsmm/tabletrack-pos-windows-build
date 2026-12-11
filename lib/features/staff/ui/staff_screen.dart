import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/admin_dialogs.dart';
import '../../../core/ui/widgets.dart';
import '../data/local_roles_repository.dart';
import '../data/local_staff.dart';
import '../data/staff_repository.dart';
import '../domain/models.dart';

final staffProvider = FutureProvider.autoDispose<List<StaffMember>>(
  (ref) {
    final services = ref.read(servicesProvider);
    return LocalStaff(services.db, services.api).members();
  },
);

final staffRolesProvider = FutureProvider.autoDispose<List<StaffRole>>(
  (ref) {
    final services = ref.read(servicesProvider);
    return LocalRolesRepository(services.db, services.api).load();
  },
);

/// ما لم يُرفع من تغييرات الموظفين، وآخر رفض من السيرفر.
typedef StaffSyncState = ({int pending, String? error});

final staffSyncProvider = FutureProvider.autoDispose<StaffSyncState>((ref) async {
  final services = ref.read(servicesProvider);
  final local = LocalStaff(services.db, services.api);
  return (pending: await local.pendingCount(), error: await local.lastError());
});

class StaffScreen extends ConsumerWidget {
  const StaffScreen({super.key});

  Future<void> _edit(BuildContext context, WidgetRef ref, [StaffMember? member]) async {
    final roles = ref.read(staffRolesProvider).value ?? const <StaffRole>[];
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => _StaffDialog(member: member, roles: roles),
    );
    if (saved != true) return;
    ref.read(noticeProvider.notifier).show('تم حفظ الموظف.', isSuccess: true);
    ref.invalidate(staffProvider);
    ref.invalidate(staffRolesProvider);
    ref.invalidate(staffSyncProvider);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, StaffMember member) async {
    final confirmed = await askConfirm(
      context,
      title: 'حذف ${member.name}',
      message: 'لن يتمكن الموظف من الدخول إلى البرنامج بعد الحذف.',
    );
    if (!confirmed) return;
    final notice = ref.read(noticeProvider.notifier);
    try {
      final services = ref.read(servicesProvider);
      await LocalStaff(services.db, services.api).delete(member.id);
      notice.show('تم حذف الموظف.', isSuccess: true);
    } on ApiException catch (error) {
      notice.show(error.displayMessage, isError: true);
    }
    ref.invalidate(staffProvider);
    ref.invalidate(staffSyncProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final session = ref.watch(sessionProvider);
    final staff = ref.watch(staffProvider);
    final roles = ref.watch(staffRolesProvider);
    final canCreate = session.can('Create Staff Member');
    final canUpdate = session.can('Update Staff Member');
    final canDelete = session.can('Delete Staff Member');
    return Row(
      children: [
        Expanded(
          child: Panel(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text('الموظفين', style: T.h1.copyWith(color: p.t1)),
                    const SizedBox(width: 8),
                    Text('${staff.value?.length ?? 0}', style: T.small.copyWith(color: p.t4)),
                    const Spacer(),
                    if (canCreate)
                      SoftButton(
                        label: 'موظف جديد',
                        icon: Icons.add,
                        height: 40,
                        onTap: () => _edit(context, ref),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Consumer(
                  builder: (context, ref, _) {
                    final sync = ref.watch(staffSyncProvider).value;
                    if (sync == null || (sync.pending == 0 && sync.error == null)) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: CardBox(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        child: Row(
                          children: [
                            StatusPill(
                              label: sync.error != null ? 'لم تُزامن' : 'بانتظار المزامنة',
                              tone: sync.error != null ? PillTone.bad : PillTone.warn,
                              dot: true,
                              height: 21,
                              fontSize: 10,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                sync.error != null
                                    ? 'محفوظة على هذا الجهاز. رفض السيرفر: ${sync.error}'
                                    : '${sync.pending} تغيير محفوظ على هذا الجهاز ولم يُرفع بعد.',
                                style: T.small.copyWith(color: p.t3, fontSize: 11),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                Expanded(
                  child: staff.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (error, _) => EmptyState(message: 'تعذّر تحميل الموظفين: $error'),
                    data: (members) => members.isEmpty
                        ? const EmptyState(message: 'لا يوجد موظفون.')
                        : ListView.separated(
                            itemCount: members.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 6),
                            itemBuilder: (context, index) {
                              final member = members[index];
                              return CardBox(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                child: Row(
                                  children: [
                                    Avatar(initial: member.initial, size: 36),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(member.name, style: T.small.copyWith(color: p.t1)),
                                          Text(
                                            '${member.role ?? 'موظف'} · ${member.email ?? ''}',
                                            style: T.tiny.copyWith(fontSize: 10.5),
                                          ),
                                        ],
                                      ),
                                    ),
                                    StatusPill(
                                      label: member.hasPin ? 'رقم سري مضبوط' : 'بدون رقم سري',
                                      tone: member.hasPin ? PillTone.good : PillTone.neutral,
                                    ),
                                    if (canUpdate)
                                      IconButton(
                                        icon: Icon(Icons.edit_outlined, size: 18, color: p.t3),
                                        onPressed: () => _edit(context, ref, member),
                                      ),
                                    if (canDelete)
                                      IconButton(
                                        icon: Icon(Icons.delete_outline, size: 18, color: p.t3),
                                        onPressed: () => _delete(context, ref, member),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 360,
          child: Panel(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('الأدوار', style: T.h1.copyWith(color: p.t1)),
                const SizedBox(height: 4),
                Text(
                  'صلاحيات كل دور تُعدّل من لوحة التحكم، وتسري هنا عند الدخول التالي.',
                  style: T.tiny.copyWith(color: p.t4, fontSize: 11),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: roles.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (error, _) => EmptyState(message: 'تعذّر تحميل الأدوار: $error'),
                    data: (list) => ListView.separated(
                      itemCount: list.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 6),
                      itemBuilder: (context, index) {
                        final role = list[index];
                        return CardBox(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(role.name, style: T.small.copyWith(color: p.t1)),
                              Text(
                                '${role.usersCount} موظف · ${role.permissions.length} صلاحية',
                                style: T.tiny.copyWith(color: p.t4, fontSize: 10.5),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StaffDialog extends ConsumerStatefulWidget {
  const _StaffDialog({this.member, required this.roles});

  final StaffMember? member;
  final List<StaffRole> roles;

  @override
  ConsumerState<_StaffDialog> createState() => _StaffDialogState();
}

class _StaffDialogState extends ConsumerState<_StaffDialog> {
  late final _name = TextEditingController(text: widget.member?.name ?? '');
  late final _email = TextEditingController(text: widget.member?.email ?? '');
  late final _phone = TextEditingController(text: widget.member?.phone ?? '');
  final _password = TextEditingController();
  final _pin = TextEditingController();
  late int? _roleId = widget.member?.roleId;
  bool _saving = false;
  String? _error;

  bool get _isNew => widget.member == null;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _pin.dispose();
    super.dispose();
  }

  String? _validate() {
    if (_name.text.trim().isEmpty || _email.text.trim().isEmpty) return 'الاسم والبريد مطلوبان.';
    if (_roleId == null) return 'اختر الدور.';
    final password = _password.text;
    if ((_isNew || password.isNotEmpty) && password.length < 8) {
      return 'كلمة المرور 8 أحرف على الأقل.';
    }
    final pin = _pin.text.trim();
    if (pin.isNotEmpty && !RegExp(r'^\d{4,6}$').hasMatch(pin)) return 'الرقم السري من 4 إلى 6 أرقام.';
    return null;
  }

  Future<void> _submit() async {
    final invalid = _validate();
    if (invalid != null) {
      setState(() => _error = invalid);
      return;
    }
    final member = widget.member;
    final body = <String, dynamic>{
      'name': _name.text.trim(),
      'email': _email.text.trim(),
      if (_phone.text.trim().isNotEmpty) 'phone_number': _phone.text.trim(),
      if (_password.text.isNotEmpty) 'password': _password.text,
      if (_pin.text.trim().isNotEmpty) 'pos_pin': _pin.text.trim(),
      // The server refuses a role change on your own account, even to the same role.
      if (member == null || _roleId != member.roleId) 'role_id': _roleId,
    };
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final services = ref.read(servicesProvider);
      await LocalStaff(services.db, services.api).save(member?.id, body);
      if (mounted) Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      setState(() {
        _saving = false;
        _error = error.displayMessage;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return AdminDialog(
      title: _isNew ? 'موظف جديد' : 'تعديل ${widget.member!.name}',
      actionLabel: _saving ? 'جارٍ الحفظ…' : 'حفظ',
      onAction: _saving ? null : _submit,
      width: 480,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PosField(label: 'الاسم', controller: _name),
          const SizedBox(height: 10),
          PosField(label: 'البريد الإلكتروني', controller: _email, latin: true),
          const SizedBox(height: 10),
          PosField(
            label: 'الهاتف (اختياري)',
            controller: _phone,
            latin: true,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 10),
          PosField(
            label: _isNew ? 'كلمة المرور' : 'كلمة مرور جديدة (اتركها فارغة لعدم التغيير)',
            controller: _password,
            obscure: true,
            latin: true,
          ),
          const SizedBox(height: 10),
          PosField(
            label: widget.member?.hasPin ?? false
                ? 'رقم سري جديد للكاشير (اختياري)'
                : 'الرقم السري للكاشير (4 إلى 6 أرقام)',
            controller: _pin,
            obscure: true,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          Text('الدور', style: T.small.copyWith(color: p.t4)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final role in widget.roles)
                SoftButton(
                  label: role.name,
                  height: 38,
                  fontSize: 12.5,
                  active: role.id == _roleId,
                  onTap: () => setState(() => _roleId = role.id),
                ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: T.small.copyWith(color: const Color(0xFFC7401F))),
          ],
        ],
      ),
    );
  }
}

// SUMMARY
// Staff page for managers: lists staff with their role and PIN state, adds,
// edits and deletes them (name, email, phone, password, role, POS PIN), and
// shows each role with its member and permission counts.
