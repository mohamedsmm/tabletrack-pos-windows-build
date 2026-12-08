import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../controllers/activation_controller.dart';
import 'activate_view.dart';

class ActivateScreen extends ConsumerWidget {
  const ActivateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(activationProvider);
    final controller = ref.read(activationProvider.notifier);
    return ActivateView(
      state: state,
      onServerChanged: controller.setServer,
      onCodeChanged: controller.setCode,
      onActivate: controller.activate,
    );
  }
}
