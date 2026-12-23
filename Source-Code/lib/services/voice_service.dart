import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'voice_command_parser.dart';

/// Minimal speech recognition contract so M5 can be tested without a microphone.
abstract class SpeechRecognizer {
  Future<bool> initialize({
    void Function(String status)? onStatus,
    void Function(String error)? onError,
  });

  Future<void> listen({
    required void Function(String transcript, bool isFinal) onResult,
  });

  Future<void> stop();

  Future<void> cancel();
}

/// Wraps Web Speech / platform speech-to-text with an offline-safe interface.
class SpeechToTextRecognizer implements SpeechRecognizer {
  final SpeechToText _speech = SpeechToText();

  @override
  Future<bool> initialize({
    void Function(String status)? onStatus,
    void Function(String error)? onError,
  }) async {
    return _speech.initialize(
      onStatus: onStatus,
      onError: (error) => onError?.call(error.errorMsg),
    );
  }

  @override
  Future<void> listen({
    required void Function(String transcript, bool isFinal) onResult,
  }) async {
    await _speech.listen(
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
        pauseFor: const Duration(seconds: 4),
        listenFor: const Duration(seconds: 15),
      ),
      onResult: (SpeechRecognitionResult result) {
        onResult(result.recognizedWords.trim(), result.finalResult);
      },
    );
  }

  @override
  Future<void> stop() => _speech.stop();

  @override
  Future<void> cancel() => _speech.cancel();
}

/// Coordinates live speech recognition and parses complete phrases into commands.
///
/// When live recognition is unavailable (unsupported browser, denied microphone,
/// offline device), [available] stays false and the caller can still submit
/// commands via the manual offline command palette.
class VoiceService {
  VoiceService({SpeechRecognizer? recognizer})
      : _recognizer = recognizer ?? SpeechToTextRecognizer();

  final SpeechRecognizer _recognizer;

  bool available = false;
  bool listening = false;
  String status = 'Voice recognition not initialized.';
  String transcript = '';
  final List<String> history = <String>[];

  static const _maxHistory = 8;

  void Function(VoiceCommand command)? onCommand;
  void Function(bool listening)? onListeningChanged;
  void Function(String status)? onStatusChanged;

  Future<void> initialize() async {
    try {
      available = await _recognizer.initialize(
        onStatus: (value) {
          if (value == 'notListening' || value == 'done') {
            listening = false;
            onListeningChanged?.call(false);
          }
        },
        onError: (message) {
          status = message.isEmpty
              ? 'Speech recognition error. Use the offline command pad.'
              : 'Speech recognition: $message. Use the offline command pad.';
          onStatusChanged?.call(status);
        },
      ).timeout(const Duration(seconds: 2));
      status = available
          ? 'Voice commands ready. Tap Start listening and speak.'
          : 'Live speech unavailable here. Use the offline command pad.';
    } catch (_) {
      available = false;
      status = 'Live speech unavailable here. Use the offline command pad.';
    }
    onStatusChanged?.call(status);
  }

  Future<bool> start() async {
    if (!available) {
      status = 'Live speech unavailable here. Use the offline command pad.';
      onStatusChanged?.call(status);
      return false;
    }
    try {
      transcript = '';
      await _recognizer.listen(
        onResult: (text, isFinal) {
          transcript = text;
          if (!isFinal || text.isEmpty) {
            onStatusChanged?.call(status);
            return;
          }
          final command = parseVoiceCommand(text);
          final entry = command.recognized
              ? '$text → ${command.summary}'
              : '$text → Unrecognized';
          history.insert(0, entry);
          if (history.length > _maxHistory) {
            history.removeRange(_maxHistory, history.length);
          }
          onCommand?.call(command);
        },
      ).timeout(const Duration(seconds: 3));
      listening = true;
      status = 'Listening... say "tap", "scroll down", "back" or "type hello".';
      onListeningChanged?.call(true);
      onStatusChanged?.call(status);
      return true;
    } catch (_) {
      listening = false;
      status = 'Could not start the microphone. Use the offline command pad.';
      onListeningChanged?.call(false);
      onStatusChanged?.call(status);
      return false;
    }
  }

  Future<void> stop() async {
    if (!listening) return;
    try {
      await _recognizer.stop();
    } catch (_) {
      // Ignore transport errors when stopping a listening session.
    }
    listening = false;
    status = 'Listening stopped. Use the offline command pad any time.';
    onListeningChanged?.call(false);
    onStatusChanged?.call(status);
  }

  Future<void> dispose() async {
    if (!listening) return;
    try {
      await _recognizer.cancel();
    } catch (_) {
      // Ignore transport errors when tearing down a listening session.
    }
    listening = false;
  }
}
