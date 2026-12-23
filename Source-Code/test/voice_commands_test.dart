import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tapfree/app.dart';
import 'package:tapfree/models/gesture_event.dart';
import 'package:tapfree/services/settings_repository.dart';
import 'package:tapfree/services/voice_command_parser.dart';
import 'package:tapfree/services/voice_service.dart';
import 'package:tapfree/state/app_controller.dart';

class _FakeRecognizer implements SpeechRecognizer {
  bool initializeResult = true;
  bool stopped = false;
  bool canceled = false;
  void Function(String transcript, bool isFinal)? onResultCallback;
  String? lastError;

  @override
  Future<bool> initialize({
    void Function(String status)? onStatus,
    void Function(String error)? onError,
  }) async {
    return initializeResult;
  }

  @override
  Future<void> listen({
    required void Function(String transcript, bool isFinal) onResult,
  }) async {
    onResultCallback = onResult;
  }

  @override
  Future<void> stop() async {
    stopped = true;
  }

  @override
  Future<void> cancel() async {
    canceled = true;
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('parseVoiceCommand', () {
    test('maps common hands-free phrases to actions', () {
      expect(parseVoiceCommand('tap').kind, VoiceCommandKind.tap);
      expect(parseVoiceCommand('Hey Tapfree, double tap!').kind,
          VoiceCommandKind.doubleTap);
      expect(parseVoiceCommand('select').kind, VoiceCommandKind.select);
      expect(parseVoiceCommand('scroll up').kind, VoiceCommandKind.scrollUp);
      expect(parseVoiceCommand('down').action, TapfreeAction.scrollDown);
      expect(parseVoiceCommand('backspace').kind, VoiceCommandKind.back);
      expect(parseVoiceCommand('clear text').kind, VoiceCommandKind.clear);
      expect(parseVoiceCommand('stop tracking').kind, VoiceCommandKind.pause);
    });

    test('extracts dictated text and ignores trailing punctuation', () {
      final command = parseVoiceCommand('Tapfree, type hello world.');
      expect(command.kind, VoiceCommandKind.type);
      expect(command.typedText, 'hello world');
      expect(command.action, TapfreeAction.type);
      expect(parseVoiceCommand('type   ').recognized, isFalse);
      expect(parseVoiceCommand('weather forecast').recognized, isFalse);
    });
  });

  test('VoiceService dispatches only final speech results', () async {
    final recognizer = _FakeRecognizer();
    final service = VoiceService(recognizer: recognizer);
    final commands = <VoiceCommand>[];
    service.onCommand = commands.add;
    await service.initialize();
    expect(service.available, isTrue);

    expect(await service.start(), isTrue);
    recognizer.onResultCallback?.call('scroll', false);
    expect(service.transcript, 'scroll');
    expect(commands, isEmpty);

    recognizer.onResultCallback?.call('scroll down', true);
    expect(commands.single.kind, VoiceCommandKind.scrollDown);
    expect(service.history.single, contains('Scroll down'));

    await service.stop();
    expect(recognizer.stopped, isTrue);
    expect(service.listening, isFalse);
  });

  test('AppController executes offline voice commands and persists draft',
      () async {
    final repository = await SettingsRepository.open();
    final recognizer = _FakeRecognizer();
    final service = VoiceService(recognizer: recognizer);
    final controller = AppController(repository, voiceService: service);
    await controller.initialize();

    controller.submitVoiceCommand('type hello world', source: 'manual');
    expect(controller.draft, 'hello world');
    expect(controller.lastVoiceCommand, 'Type "hello world"');
    expect(controller.events.first.source, 'manual');

    controller.submitVoiceCommand('back', source: 'manual');
    expect(controller.draft, 'hello worl');

    controller.submitVoiceCommand('clear text', source: 'manual');
    expect(controller.draft, '');

    expect(
      (await SettingsRepository.open()).loadDraft(),
      '',
    );
    expect(controller.voiceHistory.take(3).toList(), [
      'Clear text',
      'Backspace',
      'Type "hello world"',
    ]);
  });

  testWidgets('Voice screen exposes offline command pad and command history',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repository = await SettingsRepository.open();
    final controller = AppController(
      repository,
      voiceService: VoiceService(recognizer: _FakeRecognizer()),
    );
    await controller.initialize();
    await tester.pumpWidget(TapfreeApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Voice'));
    await tester.pumpAndSettle();

    expect(find.text('Voice backup'), findsOneWidget);
    expect(find.text('Enable voice backup'), findsOneWidget);
    expect(find.text('Start listening'), findsOneWidget);
    expect(find.text('Offline command pad'), findsOneWidget);

    await tester.tap(find.text('Tap'));
    await tester.pumpAndSettle();

    expect(controller.lastVoiceCommand, 'Tap');
    expect(find.text('Recent commands'), findsOneWidget);
    expect(find.textContaining('Neutral → Tap'), findsWidgets);
  });
}
