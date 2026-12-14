import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/admin_dialogs.dart';
import '../../../core/ui/widgets.dart';
import '../domain/models.dart';
import 'shift_screen.dart';

final pendingApprovalsProvider = FutureProvider.autoDispose<List<CashSession>>((ref) async {
  final rules = await ref.watch(registerRulesProvider.future);
  if (!rules.canApprove) return const [];
  try {
    return await ref.read(shiftRepositoryProvider).awaitingApproval();
  } on ApiException {
    return const [];
  }
});

class PendingApprovalsBar extends ConsumerStatefulWidget {
  const PendingApprovalsBar({super.key});

  @override
  ConsumerState<PendingApprovalsBar> createState() => _PendingApprovalsBarState();
}

class _PendingApprovalsBarState extends ConsumerState<PendingApprovalsBar> {
  int? _working;

  Future<void> _decide(CashSession session, bool approve) async {
    if (!approve) {
      final confirmed = await askConfirm(
        context,
        title: 'إرجاع الوردية للكاشير',
        message: 'ستعود وردية ${session.openedByName ?? ''} مفتوحة ليعيد عدّ الدرج ويغلقها من جديد.',
      );
      if (!confirmed || !mounted) return;
    }
    setState(() => _working = session.id);
    final notice = ref.read(noticeProvider.notifier);
    try {
      final repository = ref.read(shiftRepositoryProvider);
      approve ? await repository.approve(session.id) : await repository.sendBack(session.id);
      notice.show(approve ? 'تمت الموافقة على إغلاق الوردية.' : 'أُعيدت الوردية للكاشير.', isSuccess: true);
      ref.invalidate(pendingApprovalsProvider);
      ref.invalidate(shiftProvider);
    } on ApiException catch (error) {
      notice.show(
        error.code == 'register_busy'
            ? 'على هذا الدرج وردية مفتوحة الآن، أغلقها أولًا ثم أرجع هذه الوردية.'
            : cashierMessage(error),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _working = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!ref.watch(sessionProvider).can('Approve Cash Register')) return const SizedBox.shrink();
    final sessions = ref.watch(pendingApprovalsProvider).value ?? const [];
    if (sessions.isEmpty) return const SizedBox.shrink();
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Panel(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('ورديات بانتظار موافقتك (${sessions.length})', style: T.h3.copyWith(color: p.t1)),
            const SizedBox(height: 8),
            for (final session in sessions) _row(p, session),
          ],
        ),
      ),
    );
  }

  Widget _row(Palette p, CashSession session) {
    final counted = session.countedCash;
    final difference = session.difference;
    final busy = _working != null;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Expanded(
            child: Text(
              [
                session.openedByName ?? 'كاشير',
                'المتوقع ${session.expectedCash.format()}',
                if (counted != null) 'المعدود ${counted.format()}',
                'الفرق ${difference.format()}',
              ].join(' · '),
              style: T.body.copyWith(color: difference.minor == 0 ? p.t2 : p.bad),
            ),
          ),
          GhostButton(
            label: 'إرجاع للكاشير',
            height: 40,
            onTap: busy ? null : () => _decide(session, false),
          ),
          const SizedBox(width: 8),
          PrimaryButton(
            label: _working == session.id ? 'جارٍ…' : 'موافقة',
            height: 40,
            onTap: busy ? null : () => _decide(session, true),
          ),
        ],
      ),
    );
  }
}
