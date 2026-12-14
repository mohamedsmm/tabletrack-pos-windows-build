import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/db/kv_cache.dart';
import '../../activation/data/activation_repository.dart';
import '../data/license_repository.dart';

const deviceRemovedReason =
    'تم إيقاف هذا الجهاز من لوحة التحكم. فعّله من جديد بكود تفعيل.';

const _recheckEvery = Duration(hours: 1);

/// Why this till may not sell right now, or null. Checked on every sign-in,
/// every hour, and at once when the server refuses the restaurant: the plan's
/// licence first, then whether the dashboard still has the device.
final licenseGateProvider = FutureProvider<String?>((ref) async {
  ref.watch(sessionProvider.select((session) => session.userId));
  final services = ref.read(servicesProvider);
  final session = ref.read(sessionProvider);
  services.api.onAccountLocked = ref.invalidateSelf;
  final recheck = Timer(_recheckEvery, ref.invalidateSelf);
  ref.onDispose(recheck.cancel);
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
      return deviceRemovedReason;
    }
  } catch (_) {
    // Offline: the licence above already decided.
  }
  return null;
});
