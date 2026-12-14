import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/qr_painter.dart';
import '../../../core/ui/widgets.dart';
import '../controllers/activation_controller.dart';
import '../data/activation_repository.dart';
import '../domain/pairing.dart';

class PairQrTab extends ConsumerStatefulWidget {
  const PairQrTab({super.key, required this.serverUrl});

  final String serverUrl;

  @override
  ConsumerState<PairQrTab> createState() => _PairQrTabState();
}

class _PairQrTabState extends ConsumerState<PairQrTab> {
  Timer? _ticker;
  int _ticks = 0;
  String? _error;
  bool _busy = false;
  PairRequest? _request;
  int _secondsLeft = 0;
  String? _branchName;

  @override
  void initState() {
    super.initState();
    Future.microtask(_start);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _start() async {
    final services = ref.read(servicesProvider);
    setState(() {
      _busy = true;
      _error = null;
    });

    try {
      final request = await ActivationRepository(services.api).createPairRequest(
        serverUrl: widget.serverUrl,
        fingerprint: services.deviceId,
      );
      if (!mounted) return;
      setState(() {
        _request = request;
        _busy = false;
        _secondsLeft = _left(request.expiresAt);
      });
      _poll(request);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'تعذّر إنشاء كود الربط. تأكد من الاتصال بالإنترنت وعنوان السيرفر.';
      });
    }
  }

  void _poll(PairRequest request) {
    _ticker?.cancel();
    _ticks = 0;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) async {
      _ticks++;
      if (!mounted) return;

      setState(() => _secondsLeft = _left(request.expiresAt));

      // The QR dies with the request: a fresh one is one tap away.
      if (_secondsLeft <= 0) {
        _ticker?.cancel();
        if (mounted) setState(() => _request = null);
        return;
      }

      // Every second second, ask the owner's answer; two seconds is what the spec asks for.
      if (_ticks % 2 != 0) return;

      try {
        final status = await ActivationRepository(ref.read(servicesProvider).api)
            .pairStatus(uuid: request.uuid, secret: request.secret);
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
            setState(() => _branchName = status.branchName ?? 'الفرع');
          }
        }
      } catch (_) {
        // A dropped poll is not a failed pairing; the next tick tries again.
      }
    });
  }

  int _left(DateTime? expiresAt) {
    if (expiresAt == null) return 0;
    final left = expiresAt.difference(DateTime.now()).inSeconds;
    return left > 0 ? left : 0;
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final request = _request;

    if (_branchName != null) {
      return _Outcome(
        icon: Icons.check_circle_rounded,
        color: p.good,
        text: 'تم ربط الجهاز بفرع $_branchName',
      );
    }
    if (_busy) return const _Outcome(text: 'جارٍ تجهيز الكود…');
    if (_error != null) {
      return _Outcome(
        icon: Icons.wifi_off_rounded,
        color: p.bad,
        text: _error!,
        action: PrimaryButton(label: 'إعادة المحاولة', icon: Icons.refresh_rounded, onTap: _start),
      );
    }
    if (request == null) {
      return _Outcome(
        icon: Icons.timer_off_outlined,
        color: p.t3,
        text: 'انتهت مهلة الكود.',
        action: PrimaryButton(label: 'كود جديد', icon: Icons.refresh_rounded, onTap: _start),
      );
    }

    final ending = _secondsLeft <= 60;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(R.panel),
            border: Border.all(color: p.w08),
          ),
          child: CustomPaint(size: const Size.square(220), painter: QrPainter(request.qrPayload)),
        ),
        const SizedBox(height: 18),
        Text('امسح الكود من تطبيق iCodet Owner', style: T.h3.copyWith(color: p.t1), textAlign: TextAlign.center),
        const SizedBox(height: 10),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('أو اقرأ هذا الكود للمالك:', style: T.small.copyWith(color: p.t3)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: p.w05, borderRadius: BorderRadius.circular(R.chip)),
              child: Text(
                request.challenge,
                textDirection: TextDirection.ltr,
                style: T.label.copyWith(color: p.t1, letterSpacing: 3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.timer_outlined, size: 16, color: ending ? p.bad : p.t4),
            const SizedBox(width: 6),
            Text(
              'ينتهي خلال ${(_secondsLeft ~/ 60).toString().padLeft(2, '0')}:${(_secondsLeft % 60).toString().padLeft(2, '0')}',
              style: T.small.copyWith(color: ending ? p.bad : p.t4),
            ),
            const SizedBox(width: 14),
            Tappable(
              onTap: _start,
              child: Text('كود جديد', style: T.small.copyWith(color: Palette.accent, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ],
    );
  }
}

class _Outcome extends StatelessWidget {
  const _Outcome({required this.text, this.icon, this.color, this.action});

  final String text;
  final IconData? icon;
  final Color? color;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return SizedBox(
      width: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon == null)
            SizedBox.square(dimension: 36, child: CircularProgressIndicator(strokeWidth: 3, color: Palette.accent))
          else
            Icon(icon, size: 56, color: color),
          const SizedBox(height: 16),
          Text(text, style: T.body.copyWith(color: p.t1), textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 20), action!],
        ],
      ),
    );
  }
}

// SUMMARY
// The scan way of linking a till: opens a pairing request, shows its QR and spoken code with the
// time left, waits for the owner app to approve, and says when the till is linked or the code ran out.
