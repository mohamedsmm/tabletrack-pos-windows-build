import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../controllers/approval_flow_controller.dart';
import '../domain/models.dart';

/// The answer a caller gets back from the dialog.
class ApprovalOutcome {
  const ApprovalOutcome.approved(this.token) : useManagerPin = false;
  const ApprovalOutcome.managerPin()
    : token = null,
      useManagerPin = true;

  final String? token;
  final bool useManagerPin;
}

/// Asks the owner from the till and returns his approval token, or hands the decision back to
/// the manager PIN when the owner is unreachable.
Future<ApprovalOutcome?> showOwnerApprovalDialog(
  BuildContext context, {
  required String action,
  required num amount,
  int? orderId,
  String? reason,
}) => showDialog<ApprovalOutcome>(
  context: context,
  barrierDismissible: false,
  builder: (context) => OwnerApprovalDialog(
    action: action,
    amount: amount,
    orderId: orderId,
    reason: reason,
  ),
);

class OwnerApprovalDialog extends ConsumerStatefulWidget {
  const OwnerApprovalDialog({
    super.key,
    required this.action,
    required this.amount,
    this.orderId,
    this.reason,
  });

  final String action;
  final num amount;
  final int? orderId;
  final String? reason;

  @override
  ConsumerState<OwnerApprovalDialog> createState() =>
      _OwnerApprovalDialogState();
}

class _OwnerApprovalDialogState extends ConsumerState<OwnerApprovalDialog> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final controller = ref.read(approvalFlowProvider.notifier);
      final request = await controller.start(
        action: widget.action,
        amount: widget.amount,
        orderId: widget.orderId,
        reason: widget.reason,
      );

      if (!mounted) return;

      // The server says this action does not need the owner: the till carries on alone.
      if (request == null) {
        final state = ref.read(approvalFlowProvider);
        if (state.notRequired) Navigator.of(context).pop();
      }
    });
  }

  @override
  void dispose() {
    ref.read(approvalFlowProvider.notifier).reset();
    super.dispose();
  }

  String get _actionLabel => switch (widget.action) {
    'discount' => 'خصم',
    'refund' => 'استرجاع',
    'cancel_paid' => 'إلغاء أوردر مدفوع',
    'void_item' => 'إلغاء صنف',
    _ => widget.action,
  };

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final state = ref.watch(approvalFlowProvider);

    // The owner said yes: hand the token back to whoever asked.
    if (state.isApproved && state.request?.approvalToken != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          Navigator.of(context).pop(
            ApprovalOutcome.approved(state.request!.approvalToken!),
          );
        }
      });
    }

    return AlertDialog(
      backgroundColor: p.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(R.panel),
      ),
      title: Text('طلب موافقة المالك', style: T.h3.copyWith(color: p.t1)),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$_actionLabel بقيمة ${widget.amount}',
              style: T.body.copyWith(color: p.t2),
            ),
            const SizedBox(height: 16),
            _statusLine(context, p, state),
            const SizedBox(height: 8),
            Text(
              'المتبقي ${_clock(state.secondsLeft)}',
              style: T.h2.copyWith(
                color: state.secondsLeft <= 30 ? p.bad : p.t1,
              ),
            ),
            if (state.error != null) ...[
              const SizedBox(height: 12),
              Text(state.error!, style: T.body.copyWith(color: p.bad)),
            ],
          ],
        ),
      ),
      actions: [
        SoftButton(
          label: 'استخدام PIN المدير',
          onTap: () => Navigator.of(
            context,
          ).pop(const ApprovalOutcome.managerPin()),
        ),
        SoftButton(
          label: 'إلغاء الطلب',
          onTap: () async {
            await ref.read(approvalFlowProvider.notifier).cancel();
            if (context.mounted) Navigator.of(context).pop();
          },
        ),
        if (state.isPending)
          PrimaryButton(
            label: 'في انتظار المالك',
            enabled: false,
            onTap: null,
          ),
      ],
    );
  }

  Widget _statusLine(BuildContext context, Palette p, ApprovalFlowState state) {
    final (text, tone) = switch (state.request?.status) {
      ApprovalStatus.approved => ('تمت الموافقة', PillTone.good),
      ApprovalStatus.rejected => ('رفض المالك الطلب', PillTone.bad),
      ApprovalStatus.expired => ('انتهت المهلة من غير رد', PillTone.warn),
      ApprovalStatus.cancelled => ('تم إلغاء الطلب', PillTone.neutral),
      _ => ('بانتظار رد المالك على تطبيق iCodet Owner', PillTone.info),
    };

    return Row(
      children: [
        StatusPill(label: text, tone: tone),
        if (state.busy) ...[
          const SizedBox(width: 12),
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ],
      ],
    );
  }

  String _clock(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final rest = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$rest';
  }
}
