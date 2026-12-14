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

/// First tab: the owner scans this from the app and the till activates itself.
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
        _error = 'تعذّر فتح طلب التفعيل. راجع عنوان السيرفر.';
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

    return Center(
      child: SizedBox(
        width: 460,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_branchName != null) ...[
              Icon(Icons.check_circle, color: p.good, size: 64),
              const SizedBox(height: 16),
              Text(
                'تم تفعيل الجهاز على فرع $_branchName',
                style: T.h3.copyWith(color: p.t1),
                textAlign: TextAlign.center,
              ),
            ] else if (_busy)
              const CircularProgressIndicator()
            else if (_error != null) ...[
              Text(_error!, style: T.body.copyWith(color: p.bad)),
              const SizedBox(height: 16),
              PrimaryButton(label: 'حاول تاني', onTap: _start, expand: true),
            ] else if (request != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(R.panel),
                ),
                child: CustomPaint(size: const Size.square(260), painter: QrPainter(request.qrPayload)),
              ),
              const SizedBox(height: 16),
              Text(
                'امسح الكود من تطبيق iCodet Owner',
                style: T.h3.copyWith(color: p.t1),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'أو اقرأ للمالك الكود: ${request.challenge}',
                style: T.body.copyWith(color: p.t2),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'المتبقي ${(_secondsLeft ~/ 60).toString().padLeft(2, '0')}:${(_secondsLeft % 60).toString().padLeft(2, '0')}',
                style: T.body.copyWith(color: _secondsLeft <= 60 ? p.bad : p.t2),
              ),
              const SizedBox(height: 16),
              SoftButton(label: 'كود جديد', onTap: _start),
            ] else
              Column(
                children: [
                  Text(
                    'انتهت مهلة الكود.',
                    style: T.body.copyWith(color: p.t2),
                  ),
                  const SizedBox(height: 16),
                  PrimaryButton(label: 'كود جديد', onTap: _start, expand: true),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
