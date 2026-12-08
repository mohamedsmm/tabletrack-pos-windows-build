import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';

/// The cues the till plays, all short generated WAVs shipped in
/// `assets/sounds` (nothing is fetched from the network).
///
/// Two separate switches, because a restaurant may want the alerts without a
/// beep on every item:
///
///  * «التنبيهات» (Settings.dc.html): [online] when an online order arrives,
///    [ready] when a kitchen ticket turns ready.
///  * «صوت الـPOS»: [tap] on adding a line, [success] when a sale is paid,
///    [warn] when the server refuses.
enum AppCue { online, ready, tap, success, warn }

class AppSound {
  AppSound._();

  static final Map<AppCue, AudioPlayer> _players = {};

  static bool online = true;
  static bool ready = true;
  static bool posSounds = true;

  static bool isOn(AppCue cue) => switch (cue) {
        AppCue.online => online,
        AppCue.ready => ready,
        AppCue.tap || AppCue.success || AppCue.warn => posSounds,
      };

  static String _asset(AppCue cue) => switch (cue) {
        AppCue.online => 'sounds/online.wav',
        AppCue.ready => 'sounds/ready.wav',
        AppCue.tap => 'sounds/tap.wav',
        AppCue.success => 'sounds/success.wav',
        AppCue.warn => 'sounds/warn.wav',
      };

  static Future<void> play(AppCue cue) async {
    if (!isOn(cue)) return;
    try {
      final player = _players.putIfAbsent(
        cue,
        () => AudioPlayer()..setReleaseMode(ReleaseMode.stop),
      );
      await player.stop();
      await player.play(AssetSource(_asset(cue)), volume: 0.4);
    } catch (error) {
      // A till with no audio output must never fail a sale because of a cue.
      debugPrint('sound $cue failed: $error');
    }
  }
}

/// One switch per group, saved on this device only, as the design's general
/// section says. The player reads the same flags, so they cannot disagree.
class SoundSwitch extends Notifier<bool> {
  SoundSwitch(this._cue, this._key);

  final AppCue _cue;
  final String _key;

  @override
  bool build() {
    _load();
    return true;
  }

  Future<void> _load() async {
    final stored = await ref.read(servicesProvider).secure.read(_key);
    if (stored == null) return;
    _apply(stored == '1');
  }

  void _apply(bool value) {
    switch (_cue) {
      case AppCue.online:
        AppSound.online = value;
      case AppCue.ready:
        AppSound.ready = value;
      default:
        AppSound.posSounds = value;
    }
    state = value;
  }

  void set(bool value) {
    _apply(value);
    if (value) AppSound.play(_cue);
    ref.read(servicesProvider).secure.write(_key, value ? '1' : '0');
  }
}

final soundOnlineProvider = NotifierProvider<SoundSwitch, bool>(
    () => SoundSwitch(AppCue.online, 'pos.sound_online'));
final soundReadyProvider = NotifierProvider<SoundSwitch, bool>(
    () => SoundSwitch(AppCue.ready, 'pos.sound_ready'));
final posSoundsProvider = NotifierProvider<SoundSwitch, bool>(
    () => SoundSwitch(AppCue.tap, 'pos.sound_pos'));
