import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import '../services/ai_pipeline/language_detector.dart';

/// Abstract interface for Speech-to-Text (STT) services.
abstract class SpeechToTextService extends ChangeNotifier {
  Future<bool> initialize();
  Future<void> startListening({
    required Function(String text) onResult,
    required VoidCallback onSoundLevelChanged,
  });
  Future<void> stopListening();
  bool get isListening;
  double get soundLevel;
  String get lastWords;
}

/// Abstract interface for Text-to-Speech (TTS) services.
abstract class TextToSpeechService extends ChangeNotifier {
  Future<bool> initialize();
  Future<void> speak(String text);
  Future<void> stop();
  bool get isSpeaking;
}

/// Production implementation of SpeechToTextService using the speech_to_text package.
class MockSpeechToTextService extends ChangeNotifier implements SpeechToTextService {
  final stt.SpeechToText _speech = stt.SpeechToText();
  bool _isListening = false;
  double _soundLevel = 0.0;
  String _lastWords = '';

  @override
  Future<bool> initialize() async {
    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          debugPrint('STT Status: $status');
          if (status == 'notListening' || status == 'done') {
            _isListening = false;
            notifyListeners();
          }
        },
        onError: (errorNotification) {
          debugPrint('STT Error: $errorNotification');
          _isListening = false;
          notifyListeners();
        },
      );
      return available;
    } catch (e) {
      debugPrint('STT Initialization failed: $e');
      return false;
    }
  }

  @override
  Future<void> startListening({
    required Function(String text) onResult,
    required VoidCallback onSoundLevelChanged,
  }) async {
    final hasActive = await _speech.initialize();
    if (!hasActive) {
      debugPrint('STT: Speech recognition is not available.');
      return;
    }

    _isListening = true;
    _lastWords = '';
    notifyListeners();

    // Query locales to find Telugu if available
    String? targetLocaleId;
    try {
      final locales = await _speech.locales();
      for (final locale in locales) {
        if (locale.localeId.toLowerCase().startsWith('te')) {
          targetLocaleId = locale.localeId;
          break;
        }
      }
    } catch (e) {
      debugPrint('STT locales error: $e');
    }

    await _speech.listen(
      localeId: targetLocaleId, // Pass Telugu if found, otherwise uses default system locale
      onResult: (result) {
        _lastWords = result.recognizedWords;
        onResult(_lastWords);
        notifyListeners();
      },
      onSoundLevelChange: (level) {
        _soundLevel = level;
        onSoundLevelChanged();
      },
    );
  }

  @override
  Future<void> stopListening() async {
    await _speech.stop();
    _isListening = false;
    _soundLevel = 0.0;
    notifyListeners();
  }

  @override
  bool get isListening => _isListening;

  @override
  double get soundLevel => _soundLevel;

  @override
  String get lastWords => _lastWords;
}

/// Production implementation of TextToSpeechService using the flutter_tts package.
class MockTextToSpeechService extends ChangeNotifier implements TextToSpeechService {
  final FlutterTts _tts = FlutterTts();
  bool _isSpeaking = false;

  @override
  Future<bool> initialize() async {
    try {
      await _tts.setVolume(1.0);
      await _tts.setSpeechRate(0.5);
      await _tts.setPitch(1.0);
      
      _tts.setStartHandler(() {
        _isSpeaking = true;
        notifyListeners();
      });

      _tts.setCompletionHandler(() {
        _isSpeaking = false;
        notifyListeners();
      });

      _tts.setCancelHandler(() {
        _isSpeaking = false;
        notifyListeners();
      });

      _tts.setErrorHandler((msg) {
        debugPrint('TTS Error: $msg');
        _isSpeaking = false;
        notifyListeners();
      });

      return true;
    } catch (e) {
      debugPrint('TTS Initialization failed: $e');
      return false;
    }
  }

  @override
  Future<void> speak(String text) async {
    if (_isSpeaking) await stop();

    // Clean markdown before speaking to make it sound natural
    final cleanText = text
        .replaceAll(RegExp(r'\*\*'), '')
        .replaceAll(RegExp(r'\*'), '')
        .replaceAll(RegExp(r'#'), '')
        .replaceAll(RegExp(r'•'), '');

    // Detect language to set the correct voice
    final lang = LanguageDetector.detect(cleanText);
    if (lang == AppLanguage.telugu) {
      await _tts.setLanguage('te-IN');
    } else {
      await _tts.setLanguage('en-US');
    }

    _isSpeaking = true;
    notifyListeners();
    await _tts.speak(cleanText);
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
    _isSpeaking = false;
    notifyListeners();
  }

  @override
  bool get isSpeaking => _isSpeaking;
}
