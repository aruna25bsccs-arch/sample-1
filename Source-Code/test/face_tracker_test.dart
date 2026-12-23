import 'package:flutter_test/flutter_test.dart';
import 'package:tapfree/models/app_settings.dart';
import 'package:tapfree/models/gesture_event.dart';
import 'package:tapfree/models/tracking_frame.dart';
import 'package:tapfree/services/face_tracker.dart';

void main() {
  group('FaceTracker', () {
    test('calibrate stores neutral reference', () {
      final tracker = FaceTracker();
      final signal = FaceSignals(
        centroid: const Offset(0.52, 0.48),
        blinkScore: 0.1,
        smileScore: 0.2,
        confidence: 0.9,
        timestamp: DateTime(2026, 1, 1),
      );

      final profile = tracker.calibrate(signal);

      expect(profile.neutralX, closeTo(0.52, 0.001));
      expect(profile.neutralY, closeTo(0.48, 0.001));
      expect(tracker.calibration, isNotNull);
    });

    test('classify detects smile when above threshold', () {
      final tracker = FaceTracker();
      tracker.calibrate(FaceSignals(
        centroid: const Offset(0.5, 0.5),
        blinkScore: 0.05,
        smileScore: 0.1,
        confidence: 0.9,
        timestamp: DateTime(2026, 1, 1),
      ));

      final gesture = tracker.classify(
        FaceSignals(
          centroid: const Offset(0.5, 0.5),
          blinkScore: 0.05,
          smileScore: 0.9,
          confidence: 0.9,
          timestamp: DateTime(2026, 1, 1, 0, 0, 1),
        ),
        const AppSettings(smileThreshold: 0.5),
      );

      expect(gesture, GestureKind.smile);
    });

    test('classify detects head movement after calibration', () {
      final tracker = FaceTracker();
      tracker.calibrate(FaceSignals(
        centroid: const Offset(0.5, 0.5),
        blinkScore: 0.05,
        smileScore: 0.1,
        confidence: 0.9,
        timestamp: DateTime(2026, 1, 1),
      ));

      final gesture = tracker.classify(
        FaceSignals(
          centroid: const Offset(0.8, 0.5),
          blinkScore: 0.05,
          smileScore: 0.1,
          confidence: 0.9,
          timestamp: DateTime(2026, 1, 1, 0, 0, 1),
        ),
        const AppSettings(deadZone: 0.05),
      );

      expect(gesture, GestureKind.headRight);
    });
  });
}
