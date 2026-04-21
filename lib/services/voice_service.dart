import 'package:speech_to_text/speech_to_text.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Supported languages with their locale codes
class VoiceLanguage {
  final String name;
  final String code;
  final String nativeName;

  const VoiceLanguage({
    required this.name,
    required this.code,
    required this.nativeName,
  });

  static const List<VoiceLanguage> supported = [
    VoiceLanguage(name: 'English', code: 'en_IN', nativeName: 'English'),
    VoiceLanguage(name: 'Hindi', code: 'hi_IN', nativeName: 'हिन्दी'),
    VoiceLanguage(name: 'Tamil', code: 'ta_IN', nativeName: 'தமிழ்'),
    VoiceLanguage(name: 'Telugu', code: 'te_IN', nativeName: 'తెలుగు'),
    VoiceLanguage(name: 'Bengali', code: 'bn_IN', nativeName: 'বাংলা'),
    VoiceLanguage(name: 'Marathi', code: 'mr_IN', nativeName: 'मराठी'),
    VoiceLanguage(name: 'Gujarati', code: 'gu_IN', nativeName: 'ગુજરાતી'),
    VoiceLanguage(name: 'Kannada', code: 'kn_IN', nativeName: 'ಕನ್ನಡ'),
    VoiceLanguage(name: 'Malayalam', code: 'ml_IN', nativeName: 'മലയാളം'),
    VoiceLanguage(name: 'Hinglish', code: 'en_IN', nativeName: 'Hinglish'),
  ];
}

class VoiceService {
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _isInitialized = false;

  bool get isListening => _speech.isListening;

  /// Initialize speech-to-text engine
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    _isInitialized = await _speech.initialize(
      onError: (error) {
        // Handle errors silently for now; caller handles via status
      },
      onStatus: (status) {
        // Status updates: 'listening', 'notListening', 'done'
      },
    );

    // Configure TTS
    await _tts.setLanguage('en-IN');
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);

    return _isInitialized;
  }

  /// Start listening for speech with specified language
  Future<void> startListening({
    required Function(String text, bool isFinal) onResult,
    String localeId = 'en_IN',
  }) async {
    if (!_isInitialized) {
      final ok = await initialize();
      if (!ok) throw Exception('Speech recognition not available');
    }

    await _speech.listen(
      onResult: (SpeechRecognitionResult result) {
        onResult(result.recognizedWords, result.finalResult);
      },
      localeId: localeId,
      listenMode: ListenMode.dictation,
      cancelOnError: false,
      partialResults: true,
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 5),
    );
  }

  /// Stop listening
  Future<void> stopListening() async {
    await _speech.stop();
  }

  /// Speak text aloud (for confirmation)
  Future<void> speak(String text) async {
    await _tts.speak(text);
  }

  /// Stop speaking
  Future<void> stopSpeaking() async {
    await _tts.stop();
  }

  /// Dispose resources
  void dispose() {
    _speech.stop();
    _tts.stop();
  }
}
