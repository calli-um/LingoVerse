import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  Future<void> initTts() async {
    if (_initialized) return;

    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    await _tts.awaitSpeakCompletion(true);

    _initialized = true;
  }

  Future<void> speak(dynamic input, String lang) async {
    await initTts();

    final String text = input is String ? input : input?.text?.toString() ?? '';

    if (text.isEmpty) return;

    // 🔥 HARD FIX FOR URDU
    if (lang.toLowerCase().contains('ur')) {
      await _setUrduVoice();
    } else {
      await _tts.setLanguage(lang);
      await _tts.setSpeechRate(0.45);
    }

    await _tts.stop();
    await _tts.speak(text);
  }

  /// ✅ This is the REAL FIX
  Future<void> _setUrduVoice() async {
    try {
      final voices = await _tts.getVoices;

      if (voices is List) {
        for (final v in voices) {
          final map = v is Map ? v : null;
          final locale = map?['locale']?.toString().toLowerCase() ?? '';

          if (locale.contains('ur')) {
            await _tts.setVoice({
              'name': map?['name'],
              'locale': map?['locale'],
            });
            await _tts.setLanguage(map?['locale']);
            await _tts.setSpeechRate(0.35); // Urdu needs slow rate
            return;
          }
        }
      }

      // fallback
      await _tts.setLanguage('ur-PK');
      await _tts.setSpeechRate(1.0);
    } catch (e) {
      // absolute fallback
      await _tts.setLanguage('en-US');
    }
  }

  Future<void> setSpeechRate(double rate) async {
    await _tts.setSpeechRate(rate);
  }

  Future<void> stop() async => _tts.stop();
}
