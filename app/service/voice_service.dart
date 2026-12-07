import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceService {
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  Future<bool> initialize() async {
    await _tts.setSpeechRate(0.45);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    return _speech.initialize();
  }

  Future<String?> listenOnce() async {
    final available = await _speech.initialize();
    if (!available) return null;
    String? recognized;
    await _speech.listen(
      localeId: 'my_MM',
      onResult: (result) {
        if (result.finalResult) recognized = result.recognizedWords;
      },
    );
    await Future<void>.delayed(const Duration(seconds: 8));
    await _speech.stop();
    return recognized;
  }

  Future<void> speak(String text) async {
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _speech.stop();
    await _tts.stop();
  }
}
