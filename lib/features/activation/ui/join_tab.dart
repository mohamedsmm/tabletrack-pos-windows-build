import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/widgets.dart';
import '../controllers/activation_controller.dart';
import '../data/activation_repository.dart';
import '../domain/pairing.dart';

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
      setState(() => _error = 'اكتب كود الفرع أولًا.');
      return;
    }

    final services = ref.read(servicesProvider);
    setState(() => _error = null);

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
      });
      _poll(request);
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error is ApiException && error.isOffline
          ? 'تعذّر الاتصال بالسيرفر. تأكد من الإنترنت.'
          : 'لا يوجد فرع بهذا الكود. راجع الكود مع المالك.');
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
            setState(() => _status = 'تمت الموافقة. جارٍ تجهيز الجهاز.');
          }
          return;
        }

        if (status.status == 'expired') {
          _ticker?.cancel();
          setState(() {
            _request = null;
            _status = '';
            _error = 'انتهت مهلة الطلب. أرسل الطلب مرة أخرى.';
          });
        }
      } catch (_) {
        // Keep waiting: a dropped poll does not cancel the request.
      }
    });
  }

  void _cancel() {
    _ticker?.cancel();
    setState(() {
      _request = null;
      _status = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);

    if (_request != null) {
      return SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox.square(dimension: 36, child: CircularProgressIndicator(strokeWidth: 3, color: Palette.accent)),
            const SizedBox(height: 16),
            Text(_status, style: T.h3.copyWith(color: p.t1), textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text('كود الفرع: ${_code.text.trim()}', style: T.small.copyWith(color: p.t3)),
            const SizedBox(height: 20),
            GhostButton(label: 'إلغاء الطلب', onTap: _cancel),
          ],
        ),
      );
    }

    return SizedBox(
      width: 460,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PosField(
            label: 'كود الفرع',
            controller: _code,
            latin: true,
            height: 64,
            textAlign: TextAlign.center,
            style: T.h2.copyWith(color: p.t1, letterSpacing: 4),
          ),
          const SizedBox(height: 18),
          PrimaryButton(label: 'طلب الانضمام', icon: Icons.send_rounded, height: 58, expand: true, onTap: _ask),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.bad.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(R.chip),
              ),
              child: Text(_error!, style: T.small.copyWith(color: p.bad)),
            ),
          ],
        ],
      ),
    );
  }
}

// SUMMARY
// The join way of linking a till: sends a join request with the branch code, waits for the owner to
// approve it (or lets the cashier cancel), and explains a wrong code, a lost connection or a lapsed request.
