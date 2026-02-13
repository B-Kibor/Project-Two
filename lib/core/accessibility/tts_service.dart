import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TTSService {
  static FlutterTts? _flutterTts;
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;
    
    _flutterTts = FlutterTts();
    
    // Configure TTS for emergency situations
    await _flutterTts?.setLanguage('en-US');
    await _flutterTts?.setSpeechRate(0.6); // Slower for clarity during stress
    await _flutterTts?.setVolume(1.0);
    await _flutterTts?.setPitch(1.0);
    
    _isInitialized = true;
  }

  static Future<void> speak(String text, {String? languageCode}) async {
    if (!_isInitialized) await initialize();
    
    if (languageCode != null) {
      await _flutterTts?.setLanguage(languageCode);
    }
    
    // Clean text for better speech
    final cleanText = _cleanTextForSpeech(text);
    await _flutterTts?.speak(cleanText);
  }

  static Future<void> stop() async {
    await _flutterTts?.stop();
  }

  static Future<void> pause() async {
    await _flutterTts?.pause();
  }

  static String _cleanTextForSpeech(String text) {
    return text
        .replaceAll(RegExp(r'[✅❌⚠️🔊📱🔒♿🌐]'), '') // Remove emojis
        .replaceAll(RegExp(r'[^\w\s.,!?-]'), '') // Keep only essential punctuation
        .trim();
  }

  // Emergency-specific speech patterns
  static Future<void> speakEmergencyStep(String step, {bool isWarning = false}) async {
    String prefix = isWarning ? 'Warning: ' : 'Step: ';
    await speak('$prefix$step');
  }

  static Future<void> speakPhaseChange(String phase) async {
    await speak('Now showing $phase phase');
  }

  static Future<void> speakToolStatus(String tool, bool isActive) async {
    String status = isActive ? 'activated' : 'deactivated';
    await speak('$tool $status');
  }
}

class TTSNotifier extends StateNotifier<bool> {
  TTSNotifier() : super(false);

  Future<void> speak(String text) async {
    if (state) {
      state = true;
      await TTSService.speak(text);
      state = false;
    }
  }

  Future<void> stop() async {
    await TTSService.stop();
    state = false;
  }
}

final ttsProvider = StateNotifierProvider<TTSNotifier, bool>(
  (ref) => TTSNotifier(),
);