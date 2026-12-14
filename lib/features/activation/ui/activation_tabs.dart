import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/tokens.dart';
import '../controllers/activation_controller.dart';
import 'activate_view.dart';
import 'join_tab.dart';
import 'pair_qr_tab.dart';

/// The activation screen the cashier sees: scan from the owner app, type a code, or ask to join.
class ActivationTabs extends ConsumerStatefulWidget {
  const ActivationTabs({super.key});

  @override
  ConsumerState<ActivationTabs> createState() => _ActivationTabsState();
}

class _ActivationTabsState extends ConsumerState<ActivationTabs> {
  late final TextEditingController _server;

  @override
  void initState() {
    super.initState();
    _server = TextEditingController(text: ref.read(activationProvider).serverUrl);
  }

  @override
  void dispose() {
    _server.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final state = ref.watch(activationProvider);
    final controller = ref.read(activationProvider.notifier);

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: TextField(
              controller: _server,
              onChanged: controller.setServer,
              style: T.body.copyWith(color: p.t1),
              decoration: InputDecoration(
                labelText: 'عنوان السيرفر',
                filled: true,
                fillColor: p.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(R.tile),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Material(
            color: Colors.transparent,
            child: TabBar(
            labelColor: p.t1,
            unselectedLabelColor: p.t2,
            tabs: const [
              Tab(text: 'امسح من تطبيق المالك'),
              Tab(text: 'عندي كود'),
              Tab(text: 'طلب انضمام'),
            ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                PairQrTab(serverUrl: state.serverUrl),
                ActivateView(
                  state: state,
                  onServerChanged: controller.setServer,
                  onCodeChanged: controller.setCode,
                  onActivate: controller.activate,
                ),
                JoinTab(serverUrl: state.serverUrl),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
