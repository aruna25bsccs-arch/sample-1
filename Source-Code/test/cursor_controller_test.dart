import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tapfree/services/cursor_controller.dart';

void main() {
  test('hitTestTarget finds the topmost target containing the cursor', () {
    final targets = [
      const DwellTarget(
        id: 'tap',
        label: 'Tap',
        rect: Rect.fromLTWH(0, 0, 0.5, 0.5),
      ),
      const DwellTarget(
        id: 'select',
        label: 'Select',
        rect: Rect.fromLTWH(0.4, 0.4, 0.4, 0.4),
      ),
    ];

    expect(hitTestTarget(const Offset(0.2, 0.2), targets)?.id, 'tap');
    expect(hitTestTarget(const Offset(0.6, 0.6), targets)?.id, 'select');
    expect(hitTestTarget(const Offset(0.95, 0.95), targets), isNull);
  });

  test('dwellProgress rises while hovering and activates once per visit', () {
    final controller = CursorController();
    final start = DateTime(2026, 12, 23, 12);

    expect(controller.dwellProgress(id: 'tap', now: start, dwellMs: 1000), 0);
    expect(controller.dwellProgress(id: 'tap', now: start.add(const Duration(milliseconds: 500)), dwellMs: 1000), 0.5);
    expect(controller.shouldActivate(id: 'tap', now: start.add(const Duration(milliseconds: 900)), dwellMs: 1000), isFalse);
    expect(controller.shouldActivate(id: 'tap', now: start.add(const Duration(milliseconds: 1000)), dwellMs: 1000), isTrue);
    expect(controller.shouldActivate(id: 'tap', now: start.add(const Duration(milliseconds: 1100)), dwellMs: 1000), isFalse);

    expect(controller.shouldActivate(id: null, now: start.add(const Duration(milliseconds: 1200)), dwellMs: 1000), isFalse);
    expect(controller.dwellProgress(id: 'tap', now: start.add(const Duration(milliseconds: 1300)), dwellMs: 1000), 0);
    expect(controller.shouldActivate(id: 'tap', now: start.add(const Duration(milliseconds: 2300)), dwellMs: 1000), isTrue);
  });
}
