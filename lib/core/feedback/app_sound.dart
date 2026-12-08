import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';

/// The four moments the cashier hears: a tap when a line goes into the cart, a
/// success note when the order reaches the kitchen, a different warning note
/// when the server refuses, and a blip when a receipt is printed.
///
/// The files are generated WAVs shipped in `assets/sounds/` (under 300 ms,
/// quiet), so nothing is fetched from the network and nothing plays when the
/// cashier switches sound off.
enum AppCue { tap, success, warn, print }

class AppSound {
  AppSound._();

  static final Map<AppCue, AudioPlayer> _players = {};

  /// Switched from the settings screen; off means no cue is played at all.
  static bool enabled = true;

  static String _asset(AppCue cue) => switch (cue) {
        AppCue.tap => 'sounds/tap.wav',
        AppCue.success => 'sounds/success.wav',
        AppCue.warn => 'sounds/warn.wav',
        AppCue.print => 'sounds/print.wav',
      };

  static Future<void> play(AppCue cue) async {
    if (!enabled) return;
    try {
      final player = _players.putIfAbsent(
        cue,
        () => AudioPlayer()..setReleaseMode(ReleaseMode.stop),
      );
      await player.stop();
      await player.play(AssetSource(_asset(cue)), volume: 0.35);
    } catch (error) {
      // A device with no audio output must never break a sale.
      debugPrint('sound $cue failed: $error');
    }
  }
}

/// The settings switch. Kept next to the player so the screen and the player
/// can never disagree about whether sound is on.
class SoundEnabled extends Notifier<bool> {
  @override
  bool build() => AppSound.enabled;

  void set(bool value) {
    AppSound.enabled = value;
    state = value;
    if (value) AppSound.play(AppCue.tap);
  }
}

final soundEnabledProvider = NotifierProvider<SoundEnabled, bool>(SoundEnabled.new);
