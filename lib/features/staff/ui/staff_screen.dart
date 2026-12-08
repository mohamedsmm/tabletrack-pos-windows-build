import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/json.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../domain/models.dart';

final staffProvider = FutureProvider.autoDispose<List<StaffMember>>((ref) async {
  final services = ref.read(servicesProvider);
  final data = await services.api.get('/staff');
  return asMapList(data).map(StaffMember.fromJson).toList();
});

class StaffScreen extends ConsumerWidget {
  const StaffScreen({super.key});

  static const _roles = ['كاشير', 'ويتر', 'مدير فرع', 'مطبخ'];
  static const _rows = <String>[];
  static const _matrix = <String, List<String>>{};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final staff = ref.watch(staffProvider);
    final p = Palette.of(context);
    final members = staff.value ?? const <StaffMember>[];
    return Row(
      children: [
        SizedBox(
          width: 340,
          child: Panel(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text('الموظفين', style: T.h1.copyWith(color: p.t1)),
                    const Spacer(),
                    Text('${members.length}', style: T.small.copyWith(color: p.t4)),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: members.isEmpty
                      ? const EmptyState(message: 'لا يوجد موظفون.')
                      : ListView.separated(
                          itemCount: members.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 6),
                          itemBuilder: (context, index) {
                            final member = members[index];
                            return CardBox(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              child: Row(
                                children: [
                                  Avatar(initial: member.initial, size: 36),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(member.name,
                                            style: T.small.copyWith(color: p.t1)),
                                        Text(
                                          '${member.role ?? 'موظف'} · ${member.hasPin ? 'رقم سري ✓' : 'لم يضع رقمًا سريًا'}',
                                          style: T.tiny.copyWith(
                                              color: member.hasPin ? p.good : p.t4,
                                              fontSize: 10.5),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
                Text(
                  'الموظفين والأدوار تُضاف من لوحة التحكم، وتنزل للجهاز تلقائيًا. الرقم السري لكل موظف يُضبط من شاشة الدخول.',
                  style: T.tiny.copyWith(color: p.t5, fontSize: 10.5, height: 1.6),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Panel(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text('الموظفين والصلاحيات',
                        style: T.h1.copyWith(color: p.t1)),
                    const Spacer(),
                    const StatusPill(label: 'مسموح', tone: PillTone.good),
                    const SizedBox(width: 6),
                    const StatusPill(label: 'بموافقة مدير', tone: PillTone.warn),
                    const SizedBox(width: 6),
                    const StatusPill(label: 'ممنوع', tone: PillTone.neutral),
                  ],
                ),
                const SizedBox(height: 4),
                Text('الصلاحيات تُدار من لوحة التحكم، وهذا عرض لما يفعله كل دور على هذا الجهاز.',
                    style: T.tiny.copyWith(color: p.t4, fontSize: 11.5)),
                const SizedBox(height: 12),
                Expanded(
                  child: _rows.isEmpty
                      ? const _PermsPending()
                      : CardBox(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text('الإجراء',
                                  style: T.tiny.copyWith(color: p.t4)),
                            ),
                            for (final role in _roles)
                              Expanded(
                                child: Center(
                                  child: Text(role,
                                      style: T.tiny.copyWith(color: p.t4)),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Expanded(
                          child: ListView.separated(
                            itemCount: _rows.length,
                            separatorBuilder: (context, index) => const Divider(height: 1),
                            itemBuilder: (context, index) {
                              final row = _rows[index];
                              final cells = _matrix[row] ?? const ['ممنوع', 'ممنوع', 'ممنوع', 'ممنوع'];
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  children: [
                                    Expanded(
                                      flex: 3,
                                      child: Text(row,
                                          style: T.small.copyWith(
                                              color: p.t2, fontSize: 12.5)),
                                    ),
                                    for (final cell in cells)
                                      Expanded(
                                        child: Center(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 5),
                                            decoration: BoxDecoration(
                                              color: switch (cell) {
                                                'مسموح' => p.good.withValues(alpha: 0.12),
                                                'بموافقة مدير' =>
                                                  const Color(0xFFF59E0B).withValues(alpha: 0.16),
                                                _ => p.w05,
                                              },
                                              borderRadius: BorderRadius.circular(9),
                                            ),
                                            child: Text(
                                              cell,
                                              style: T.tiny.copyWith(
                                                fontSize: 10.5,
                                                color: switch (cell) {
                                                  'مسموح' => p.good,
                                                  'بموافقة مدير' => const Color(0xFFB45309),
                                                  _ => p.t4,
                                                },
                                              ),
                                            ),
                                          ),
                                        ),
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
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PermsPending extends StatelessWidget {
  const _PermsPending();

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.lock_clock_outlined, size: 34, color: p.t4),
            const SizedBox(height: 10),
            Text('مصفوفة الصلاحيات قيد التطوير',
                style: T.h3.copyWith(color: p.t2), textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(
              'محتاجة من السيرفر قائمة الأدوار والصلاحيات لكل دور. لحد ما توصل، مفيش مصفوفة بتتعرض هنا بدل ما تتعرض صلاحيات مش حقيقية.',
              style: T.small.copyWith(color: p.t4, height: 1.7),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
