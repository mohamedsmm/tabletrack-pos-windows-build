import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/arabic_date.dart';
import '../../../core/config/app_config.dart';
import '../../../core/money.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../controllers/lock_controller.dart';
import '../domain/models.dart';
import '../../activation/ui/activate_screen.dart';
import 'lock_view.dart';

class LockScreen extends ConsumerWidget {
  const LockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(lockProvider);
    final controller = ref.read(lockProvider.notifier);
    final session = ref.watch(sessionProvider);
    return LockView(
      state: state.copyWith(
        branchName: session.branchName ?? state.branchName,
        restaurantName: session.restaurantName ?? state.restaurantName,
        deviceName: session.machineAlias ?? state.deviceName,
      ),
      dark: session.themeDark,
      onToggleTheme: () => ref.read(sessionProvider.notifier).setTheme(!session.themeDark),
      onSelect: controller.select,
      onDeselect: controller.deselect,
      onDigit: controller.append,
      onBackspace: controller.backspace,
      onClear: controller.clearPin,
      onSubmit: controller.submitPin,
      onAmount: controller.setOpeningAmount,
      onOpenShift: controller.openShift,
      onPasswordLogin: controller.loginWithPassword,
      onRefreshUsers: controller.load,
      onActivate: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const ActivateScreen()),
      ),
    );
  }
}
