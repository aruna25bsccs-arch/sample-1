import 'package:flutter_test/flutter_test.dart';
import 'package:tapfree/models/gesture_event.dart';

void main() {
  test('gesture events round-trip through JSON', () {
    final event = GestureEvent(
      gesture: GestureKind.blink,
      action: TapfreeAction.tap,
      confidence: 0.91,
      timestamp: DateTime(2026, 12, 22, 20, 30),
    );

    final restored = GestureEvent.fromJson(event.toJson());
    expect(restored.gesture, GestureKind.blink);
    expect(restored.action, TapfreeAction.tap);
    expect(restored.confidence, closeTo(0.91, 0.0001));
    expect(restored.timestamp, event.timestamp);
    expect(restored.gesture.label, 'Blink');
    expect(restored.action.label, 'Tap');
  });

  test('unknown actions map to tap fallback', () {
    final restored = GestureEvent.fromJson({
      'gesture': 'nope',
      'action': 'teleport',
      'confidence': 0.5,
    });
    expect(restored.gesture, GestureKind.neutral);
    expect(restored.action, TapfreeAction.tap);
  });
}
