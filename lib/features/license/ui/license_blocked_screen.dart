import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../plan_payment/ui/plan_payment_dialog.dart';
import '../controllers/license_gate.dart';
import '../domain/license_models.dart';

/// Shown instead of the till when the plan or the device may not sell.
class LicenseBlockedScreen extends ConsumerWidget {
  const LicenseBlockedScreen({super.key, required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = Palette.of(context);
    final checking = ref.watch(licenseGateProvider).isLoading;
    return Scaffold(
      backgroundColor: p.bg,
      body: Center(
        child: Panel(
          width: 460,
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_clock_outlined, size: 40, color: p.bad),
              const SizedBox(height: 14),
              Text('لا يمكن البيع على هذا الجهاز', style: T.h1.copyWith(color: p.t1)),
              const SizedBox(height: 8),
              Text(
                reason,
                textAlign: TextAlign.center,
                style: T.body.copyWith(color: p.t4, height: 1.7),
              ),
              const SizedBox(height: 20),
              PrimaryButton(
                label: checking ? 'جارٍ التحقق…' : 'إعادة التحقق',
                expand: true,
                onTap: checking ? null : () => ref.invalidate(licenseGateProvider),
              ),
              // Renewing does not lift a suspension; only the platform admin can.
              if (reason != deviceRemovedReason && reason != accountSuspendedReason) ...[
                const SizedBox(height: 10),
                SoftButton(
                  label: 'تجديد الاشتراك بالبطاقة',
                  icon: Icons.credit_card_rounded,
                  expand: true,
                  onTap: () async {
                    if (await showPlanPaymentDialog(context)) ref.invalidate(licenseGateProvider);
                  },
                ),
              ],
              if (reason == deviceRemovedReason) ...[
                const SizedBox(height: 10),
                GhostButton(
                  label: 'التفعيل بكود جديد',
                  expand: true,
                  onTap: () => ref.read(sessionProvider.notifier).deactivate(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
