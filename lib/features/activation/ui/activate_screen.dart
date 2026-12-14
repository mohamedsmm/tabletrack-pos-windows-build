import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../controllers/activation_controller.dart';
import 'activation_tabs.dart';

class ActivateScreen extends ConsumerWidget {
  const ActivateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const ActivationTabs();
  }
}
