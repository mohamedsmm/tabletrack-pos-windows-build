import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../controllers/activation_controller.dart';
import '../data/activation_repository.dart';
import '../domain/pairing.dart';

/// Third tab: the till asks to join with the branch code and waits for the owner to approve.
class JoinTab extends ConsumerStatefulWidget {
  const JoinTab({super.key, required this.serverUrl});

  final String serverUrl;

  @override
  ConsumerState<JoinTab> createState() => _JoinTabState();
}

class _JoinTabState extends ConsumerState<JoinTab> {
  final _code = TextEditingController();
  Timer? _ticker;
  String? _error;
  bool _busy = false;
  PairRequest? _request;
  String _status = '';

  @override
  void dispose() {
    _ticker?.cancel();
    _code.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    if (_code.text.trim().isEmpty) {
      setState(() => _error = 'اكتب كود الفرع الأول.');
      return;
    }

    final services = ref.read(servicesProvider);
    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final request = await ActivationRepository(services.api).createJoinRequest(
        serverUrl: widget.serverUrl,
        branchCode: _code.text.trim(),
        fingerprint: services.deviceId,
      );
      if (!mounted) return;
      setState(() {
        _request = request;
        _status = 'بانتظار موافقة المالك';
        _busy = false;
      });
      _poll(request);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'مفيش فرع بالكود ده. راجع الكود مع المالك.';
      });
    }
  }

  void _poll(PairRequest request) {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 3), (_) async {
      try {
        final status = await ActivationRepository(ref.read(servicesProvider).api)
            .joinStatus(uuid: request.uuid, secret: request.secret);
        if (!mounted) return;

        if (status.isApproved && status.deviceToken != null) {
          _ticker?.cancel();
          await ref
              .read(activationProvider.notifier)
              .completeFromPairing(
                machineToken: status.deviceToken!,
                publicId: status.devicePublicId ?? '',
                branchId: status.branchId ?? 0,
                branchName: status.branchName,
              );
          if (mounted) {
            setState(() => _status = 'تمت الموافقة. جاري تجهيز الجهاز.');
          }
          return;
        }

        if (status.status == 'expired') {
          _ticker?.cancel();
          setState(() {
            _request = null;
            _status = '';
            _error = 'انتهت مهلة الطلب. اطلب الانضمام تاني.';
          });
        }
      } catch (_) {
        // Keep waiting: a dropped poll does not cancel the request.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final waiting = _request != null;

    return Center(
      child: SizedBox(
        width: 460,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'طلب انضمام',
              style: T.h2.copyWith(color: p.t1),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'اكتب كود الفرع اللي المالك ادّاه لك، وهو هيوافق على الجهاز من التطبيق.',
              style: T.body.copyWith(color: p.t2),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _code,
              enabled: !waiting,
              textAlign: TextAlign.center,
              style: T.h3.copyWith(color: p.t1),
              decoration: InputDecoration(
                hintText: 'كود الفرع',
                filled: true,
                fillColor: p.card,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(R.tile),
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_error != null) ...[
              Text(_error!, style: T.body.copyWith(color: p.bad)),
              const SizedBox(height: 12),
            ],
            if (waiting) ...[
              const CircularProgressIndicator(),
              const SizedBox(height: 12),
              Text(_status, style: T.body.copyWith(color: p.t2)),
            ] else
              PrimaryButton(
                label: 'اطلب الانضمام',
                onTap: _busy ? null : _ask,
                expand: true,
              ),
          ],
        ),
      ),
    );
  }
}
