import 'dart:async' show unawaited;
import 'package:flutter/services.dart';

/// Local native mixer, with safe fallback on other targets and widget tests.
class Run47Audio {
  Run47Audio._();
  static final Run47Audio instance = Run47Audio._();
  static const _channel = MethodChannel('dragon_lunaryvell/audio');
  bool muted = false;
  bool get voiceAvailable => false;

  Future<void> _invoke(String method, [String? argument]) async {
    try {
      await _channel.invokeMethod<void>(method, argument);
    } on MissingPluginException {
      // No native mixer.
    } on PlatformException {
      // An audio failure never interrupts combat.
    }
  }

  void start() {
    if (!muted) unawaited(_invoke('start'));
  }
  void stop() => unawaited(_invoke('stop'));
  void toggleMute() {
    muted = !muted;
    if (muted) { stop(); } else { start(); }
  }
  void cue(String cue) {
    if (!muted) unawaited(_invoke('cue', cue));
  }
  // Android narration is caption-only until an offline voice is verified.
  void speak(String line, {void Function(int)? onBoundary,
      void Function()? onFinished, String speaker = '',
      String emotion = 'whisper'}) {}
  void stopNarration() {}
}
