import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/db/kv_cache.dart';
import '../../activation/data/activation_repository.dart';
import '../data/license_repository.dart';

/// Why this till may not sell right now, or null. Checked on every sign-in:
/// the plan's licence first, then whether the dashboard still has the device.
final licenseGateProvider = FutureProvider<String?>((ref) async {
  ref.watch(sessionProvider.select((session) => session.userId));
  final services = ref.read(servicesProvider);
  final session = ref.read(sessionProvider);
  try {
    final license = await LicenseRepository(
      services.api,
      KvCache(services.db),
      services.license,
    ).load(session);
    final reason = license.blockReason;
    if (reason != null) return reason;
  } catch (_) {
    // No answer and nothing saved yet: a first start without internet still sells.
  }
  final token = session.machineToken;
  if (token == null) return null;
  try {
    final active = await ActivationRepository(services.api).check(token);
    if (!active) {
      return 'تم إيقاف هذا الجهاز من لوحة التحكم. فعّله من جديد بكود تفعيل.';
    }
  } catch (_) {
    // Offline: the licence above already decided.
  }
  return null;
});
