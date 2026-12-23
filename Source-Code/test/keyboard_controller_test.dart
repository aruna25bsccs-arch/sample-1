import 'package:flutter_test/flutter_test.dart';
import 'package:tapfree/services/keyboard_controller.dart';

void main() {
  test('keyboard grid has 32 keys including controls', () {
    expect(KeyboardController.rows.length, 4);
    expect(KeyboardController.keyCount, 32);
    expect(KeyboardController.keys.last.label, 'Enter');
    expect(KeyboardController.keys
        .where((k) => k.kind == KeyboardKeyKind.character)
        .length, 28);
  });

  test('applyKey handles characters, space, backspace, clear and enter', () {
    expect(KeyboardController.applyKey('hi', const KeyboardKey('a', KeyboardKeyKind.character, value: 'a')), 'hia');
    expect(KeyboardController.applyKey('hi', KeyboardController.spaceKey), 'hi ');
    expect(KeyboardController.applyKey('hi', KeyboardController.backspaceKey), 'h');
    expect(KeyboardController.applyKey('', KeyboardController.backspaceKey), '');
    expect(KeyboardController.applyKey('hi', KeyboardController.enterKey), 'hi\n');
    expect(KeyboardController.applyKey('hi', KeyboardController.clearKey), '');
  });

  test('scan selection wraps and dwell activates once until selection moves', () {
    final controller = KeyboardController();
    final start = DateTime(2026, 12, 23, 13);

    expect(controller.selectedIndex, 0);
    expect(controller.moveSelection(-1), isTrue);
    expect(controller.selectedIndex, 31);
    expect(controller.moveSelection(1), isTrue);
    expect(controller.selectedIndex, 0);
    expect(controller.moveSelection(KeyboardController.columns), isTrue);
    expect(controller.selectedIndex, 8);

    expect(controller.dwellProgress(now: start, dwellMs: 1000), 0);
    expect(controller.dwellProgress(now: start.add(const Duration(milliseconds: 500)), dwellMs: 1000), 0.5);
    expect(controller.shouldActivate(now: start.add(const Duration(milliseconds: 900)), dwellMs: 1000), isFalse);
    expect(controller.shouldActivate(now: start.add(const Duration(milliseconds: 1000)), dwellMs: 1000), isTrue);
    expect(controller.shouldActivate(now: start.add(const Duration(milliseconds: 1100)), dwellMs: 1000), isFalse);

    expect(controller.moveSelection(1), isTrue);
    expect(controller.dwellProgress(now: start.add(const Duration(milliseconds: 1200)), dwellMs: 1000), 0);
    expect(controller.shouldActivate(now: start.add(const Duration(milliseconds: 2200)), dwellMs: 1000), isTrue);
  });
}
