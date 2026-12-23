import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tapfree/app.dart';
import 'package:tapfree/models/app_settings.dart';
import 'package:tapfree/models/gesture_event.dart';
import 'package:tapfree/models/tracking_frame.dart';
import 'package:tapfree/services/settings_repository.dart';
import 'package:tapfree/services/voice_service.dart';
import 'package:tapfree/state/app_controller.dart';
import 'package:tapfree/theme/app_theme.dart';

class _NoopRecognizer implements SpeechRecognizer {
  @override
  Future<bool> initialize({
    void Function(String status)? onStatus,
    void Function(String error)? onError,
  }) async =>
      false;

  @override
  Future<void> listen({
    required void Function(String transcript, bool isFinal) onResult,
  }) async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> cancel() async {}
}

AppController _makeController(SettingsRepository repository) => AppController(
      repository,
      voiceService: VoiceService(recognizer: _NoopRecognizer()),
    );

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugin.csdcorp.com/speech_to_text'),
      (call) async => false,
    );
  });

  test('gesture mapping, calibration reset and restore defaults persist offline',
      () async {
    final repository = await SettingsRepository.open();
    final controller = _makeController(repository);
    await controller.initialize();

    controller.setGestureMapping('blink', 'scrollDown');
    expect(controller.actionForGesture(GestureKind.blink),
        TapfreeAction.scrollDown);
    expect(repository.loadSettings().gestureMapping['blink'], 'scrollDown');

    controller.setFaceSignals(FaceSignals(
      centroid: const Offset(0.42, 0.58),
      blinkScore: 0.1,
      smileScore: 0.2,
      confidence: 0.9,
      timestamp: DateTime.now(),
    ));
    await controller.calibrate();
    expect(controller.calibration, isNotNull);
    expect(controller.calibration!.neutralX, closeTo(0.42, 0.0001));
    expect(repository.loadCalibration(), isNotNull);

    await controller.resetCalibration();
    expect(controller.calibration, isNull);
    expect(repository.loadCalibration(), isNull);

    controller.updateSettings((s) => s.copyWith(
          headSensitivity: 2.1,
          themeMode: ThemeMode.dark,
          highContrast: true,
        ));
    await controller.resetSettings();
    expect(controller.settings.toJson(), const AppSettings().toJson());
    expect(repository.loadSettings().toJson(), const AppSettings().toJson());
  });

  test('high contrast theme raises contrast and strengthens borders', () {
    final normal = AppTheme.light(highContrast: false);
    final contrast = AppTheme.light(highContrast: true);

    final normalBorder =
        (normal.cardTheme.shape! as RoundedRectangleBorder).side.width;
    final contrastBorder =
        (contrast.cardTheme.shape! as RoundedRectangleBorder).side.width;
    expect(contrastBorder, greaterThan(normalBorder));
    expect(contrast.sliderTheme.trackHeight,
        greaterThan(normal.sliderTheme.trackHeight!));
    expect(contrast.focusColor, isNot(normal.focusColor));
  });

  testWidgets('Settings screen exposes sliders, calibration, mapping and accessibility controls',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repository = await SettingsRepository.open();
    final controller = _makeController(repository);
    await controller.initialize();
    await tester.pumpWidget(TapfreeApp(controller: controller));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Tracking & sensitivity'), findsOneWidget);
    expect(find.text('Gesture thresholds'), findsOneWidget);
    expect(find.text('Calibration'), findsOneWidget);
    expect(find.text('Gesture mapping'), findsWidgets);
    expect(find.text('Appearance & accessibility'), findsOneWidget);
    expect(find.text('Head sensitivity'), findsOneWidget);
    expect(find.text('Blink threshold'), findsOneWidget);
    expect(find.text('Smile threshold'), findsOneWidget);
    expect(find.text('Calibrate neutral pose'), findsOneWidget);
    expect(find.text('Reset calibration'), findsOneWidget);
    expect(find.text('High contrast'), findsOneWidget);
    expect(find.text('Restore defaults'), findsOneWidget);
    expect(find.byType(Slider), findsNWidgets(8));

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(controller.settings.themeMode, ThemeMode.dark);

    await tester.tap(find.text('High contrast'));
    await tester.pumpAndSettle();
    expect(controller.settings.highContrast, isTrue);

    await tester.tap(find.text('Restore defaults'));
    await tester.pumpAndSettle();
    expect(find.text('Restore defaults?'), findsOneWidget);
    await tester.tap(find.text('Restore'));
    await tester.pumpAndSettle();
    expect(controller.settings.toJson(), const AppSettings().toJson());
  });
}
