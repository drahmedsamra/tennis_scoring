import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class VoiceUmpireService {
  VoiceUmpireService({this.enabled = true});

  final bool enabled;
  FlutterTts? _tts;
  Future<void>? _initFuture;
  int _requestId = 0;

  Future<void> _ensureInitialized() {
    if (!enabled) return Future<void>.value();
    return _initFuture ??= _init();
  }

  Future<void> _init() async {
    try {
      final tts = FlutterTts();
      await tts.setLanguage('en-US');
      // Web speechSynthesis uses 1.0 as normal speed; mobile uses ~0.5.
      await tts.setSpeechRate(kIsWeb ? 1.0 : 0.5);
      await tts.setVolume(1.0);
      await tts.setPitch(1.0);
      await tts.awaitSpeakCompletion(false);
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        // 0 = QUEUE_FLUSH so rapid taps immediately replace previous speech.
        await tts.setQueueMode(0);
      }
      _tts = tts;
    } catch (_) {
      _tts = null;
    }
  }

  Future<void> speak(String phrase) async {
    if (!enabled || phrase.trim().isEmpty) return;
    final token = ++_requestId;
    try {
      await _ensureInitialized();
      final tts = _tts;
      if (tts == null || token != _requestId) return;

      // Cancel any in-flight speech immediately and let the TTS engine settle
      // (prevents Chrome/macOS speechSynthesis from queuing or repeating).
      await tts.stop();
      await Future<void>.delayed(const Duration(milliseconds: 90));
      if (token != _requestId) return;

      await tts.speak(phrase);
    } catch (_) {
      // Silently ignore TTS platform errors so scoring is never interrupted.
    }
  }

  Future<void> stop() async {
    _requestId++;
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}
