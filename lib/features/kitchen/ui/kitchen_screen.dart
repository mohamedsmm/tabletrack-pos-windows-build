import 'package:flutter/material.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/feedback/alerts_watcher.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/arabic_date.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../../orders/controllers/providers.dart';
import '../domain/models.dart';
import 'kitchen_view.dart';

class KitchenScreen extends ConsumerWidget {
  const KitchenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    watchKitchenReady(ref);
    final kots = ref.watch(kitchenProvider);
    return KitchenView(
      tickets: kots.value ?? const [],
      loading: kots.isLoading && !kots.hasValue,
      error: kots.hasError ? cashierMessage(kots.error) : null,
      onRefresh: () => ref.invalidate(kitchenProvider),
    );
  }
}

