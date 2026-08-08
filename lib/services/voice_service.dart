import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

class VoiceService with ChangeNotifier {
  VoiceService._internal();
  static final VoiceService instance = VoiceService._internal();
  factory VoiceService() => instance;

  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _flutterTts = FlutterTts();

  bool _isListening = false;
  bool _isInitialized = false;
  bool get isListening => _isListening;

  Future<bool> initialize() async {
    _isInitialized = await _speech.initialize(
      onError: (val) {
        print('Voice Error: $val');
        if (_isListening) {
          _isListening = false;
          notifyListeners();
        }
      },
      onStatus: (status) {
        print('Voice Status: $status');
        if (status == 'notListening' || status == 'done') {
          if (_isListening) {
            _isListening = false;
            notifyListeners();
          }
        }
      },
    );

    // Siri / Google Assistant tuning
    await _flutterTts.setLanguage("en-US");
    await _flutterTts.setPitch(1.02); // Slightly crisp pitch
    await _flutterTts.setSpeechRate(0.52); // Fluid, conversational speed

    return _isInitialized;
  }

  Future<void> startListening({
    required Function(String) onResult,
    required Function() onListeningStart,
    required Function() onListeningEnd,
  }) async {
    if (_isListening) return;

    if (!_isInitialized || !_speech.isAvailable) {
      bool available = await initialize();
      if (!available) {
        print('Speech recognition not available on this device');
        return;
      }
    }

    _isListening = true;
    notifyListeners();
    onListeningStart();

    await _speech.listen(
      onResult: (result) {
        onResult(result.recognizedWords);
      },
      listenFor: const Duration(seconds: 15),
      pauseFor: const Duration(seconds: 4),
      localeId: 'en_US',
      listenOptions: stt.SpeechListenOptions(
        partialResults: true,
        listenMode: stt.ListenMode.dictation,
        cancelOnError: false,
      ),
    );
  }

  Future<void> stopListening() async {
    if (!_isListening) return;
    await _speech.stop();
    _isListening = false;
    notifyListeners();
  }

  Future<void> speak(String text) async {
    // Stop any speech currently playing to avoid overlap
    await _flutterTts.stop();
    await _flutterTts.speak(text);
  }
}
