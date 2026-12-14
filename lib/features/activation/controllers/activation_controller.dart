import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/config/app_config.dart';
import '../../../core/session/session.dart';
import '../data/activation_repository.dart';
import '../domain/activation_state.dart';
export '../domain/activation_state.dart';


class ActivationController extends Notifier<ActivationState> {
  @override
  ActivationState build() {
    final session = ref.read(sessionProvider);
    return ActivationState(
      serverUrl: session.baseUrl ?? AppConfig.defaultBaseUrl,
      // Each till starts with its computer's name, so two tills never show up under one name.
      machineAlias: kIsWeb ? 'جهاز الكاشير' : 'كاشير ${Platform.localHostname}',
    );
  }

  void setServer(String value) => state = state.copyWith(serverUrl: value, clearError: true);

  void setCode(String value) => state = state.copyWith(code: value, clearError: true);

  void setAlias(String value) => state = state.copyWith(machineAlias: value);

  /// Step 1 links the device, step 2 loads the branch, step 3 is ready.
  Future<bool> activate() async {
    final services = ref.read(servicesProvider);
    state = state.copyWith(loading: true, step: 0, clearError: true);
    final target = AppConfig.normalizeServerUrl(state.serverUrl);
    if (target.url != state.serverUrl) {
      state = state.copyWith(serverUrl: target.url);
    }
    try {
      final result = await ActivationRepository(services.api).activate(
        serverUrl: target.url,
        code: state.code.replaceAll('-', '').trim(),
        deviceId: services.deviceId,
        alias: state.machineAlias,
      );
      state = state.copyWith(step: 1);
      final session = ref.read(sessionProvider).copyWith(
            baseUrl: target.url,
            machineToken: result.machineToken,
            machinePublicId: result.publicId,
            machineAlias: state.machineAlias,
            restaurantId: result.restaurantId,
            restaurantName: result.restaurantName,
            branchName: result.branchName,
            activatedAt: DateTime.now(),
          );
      await ref.read(sessionProvider.notifier).update(session);
      state = state.copyWith(loading: false, step: 2);
      ref.read(connectivityProvider.notifier).markOnline();
      return true;
    } on ApiException catch (error) {
      ref.read(connectivityProvider.notifier).report(online: !error.isOffline);
      final reason = error.isOffline && target.upgraded
          ? 'المتصفح يشترط اتصالًا مشفّرًا (https) لأن التطبيق يعمل على https، '
              'فالعنوان تحوّل إلى https ومافيش رد. استخدم عنوانًا يدعم https.'
          : error.displayMessage;
      state = state.copyWith(loading: false, error: reason, step: 0);
      return false;
    } catch (error) {
      state = state.copyWith(
        loading: false,
        error: 'تعذّر التفعيل. راجع عنوان السيرفر والكود.',
        step: 0,
      );
      return false;
    }
  }

  /// The owner approved a QR pairing or a join request: the till already holds its machine
  /// token, so this only writes the session and finishes the way the activation code does.
  Future<void> completeFromPairing({
    required String machineToken,
    required String publicId,
    required int branchId,
    String? branchName,
  }) async {
    final session = ref.read(sessionProvider).copyWith(
          baseUrl: state.serverUrl,
          machineToken: machineToken,
          machinePublicId: publicId,
          machineAlias: state.machineAlias,
          branchName: branchName,
          activatedAt: DateTime.now(),
        );
    await ref.read(sessionProvider.notifier).update(session);
    state = state.copyWith(loading: false, step: 2, clearError: true);
    ref.read(connectivityProvider.notifier).markOnline();
  }

  Future<void> reset() async {
    final session = ref.read(sessionProvider);
    await ref.read(sessionProvider.notifier).update(Session(
          baseUrl: session.baseUrl,
          deviceId: session.deviceId,
          themeDark: session.themeDark,
          language: session.language,
        ));
    state = state.copyWith(code: '', step: 0, clearError: true);
  }
}

final activationProvider =
    NotifierProvider<ActivationController, ActivationState>(ActivationController.new);
