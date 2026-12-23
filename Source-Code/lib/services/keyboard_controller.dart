/// Pure logic for the head-scanned, dwell-to-type on-screen keyboard.
///
/// Keys are arranged in a fixed 8 x 4 grid so head left/right moves one key
/// and head up/down moves one full row.
enum KeyboardKeyKind { character, backspace, space, clear, enter }

class KeyboardKey {
  const KeyboardKey(this.label, this.kind, {this.value = ''});

  final String label;
  final KeyboardKeyKind kind;
  final String value;

  bool get isControl => kind != KeyboardKeyKind.character;
}

class KeyboardController {
  static const int columns = 8;

  static const backspaceKey = KeyboardKey('Backspace', KeyboardKeyKind.backspace);
  static const spaceKey = KeyboardKey('Space', KeyboardKeyKind.space, value: ' ');
  static const clearKey = KeyboardKey('Clear', KeyboardKeyKind.clear);
  static const enterKey = KeyboardKey('Enter', KeyboardKeyKind.enter);

  static const List<List<KeyboardKey>> rows = [
    [
      KeyboardKey('a', KeyboardKeyKind.character, value: 'a'),
      KeyboardKey('b', KeyboardKeyKind.character, value: 'b'),
      KeyboardKey('c', KeyboardKeyKind.character, value: 'c'),
      KeyboardKey('d', KeyboardKeyKind.character, value: 'd'),
      KeyboardKey('e', KeyboardKeyKind.character, value: 'e'),
      KeyboardKey('f', KeyboardKeyKind.character, value: 'f'),
      KeyboardKey('g', KeyboardKeyKind.character, value: 'g'),
      KeyboardKey('h', KeyboardKeyKind.character, value: 'h'),
    ],
    [
      KeyboardKey('i', KeyboardKeyKind.character, value: 'i'),
      KeyboardKey('j', KeyboardKeyKind.character, value: 'j'),
      KeyboardKey('k', KeyboardKeyKind.character, value: 'k'),
      KeyboardKey('l', KeyboardKeyKind.character, value: 'l'),
      KeyboardKey('m', KeyboardKeyKind.character, value: 'm'),
      KeyboardKey('n', KeyboardKeyKind.character, value: 'n'),
      KeyboardKey('o', KeyboardKeyKind.character, value: 'o'),
      KeyboardKey('p', KeyboardKeyKind.character, value: 'p'),
    ],
    [
      KeyboardKey('q', KeyboardKeyKind.character, value: 'q'),
      KeyboardKey('r', KeyboardKeyKind.character, value: 'r'),
      KeyboardKey('s', KeyboardKeyKind.character, value: 's'),
      KeyboardKey('t', KeyboardKeyKind.character, value: 't'),
      KeyboardKey('u', KeyboardKeyKind.character, value: 'u'),
      KeyboardKey('v', KeyboardKeyKind.character, value: 'v'),
      KeyboardKey('w', KeyboardKeyKind.character, value: 'w'),
      KeyboardKey('x', KeyboardKeyKind.character, value: 'x'),
    ],
    [
      KeyboardKey('y', KeyboardKeyKind.character, value: 'y'),
      KeyboardKey('z', KeyboardKeyKind.character, value: 'z'),
      KeyboardKey('.', KeyboardKeyKind.character, value: '.'),
      KeyboardKey(',', KeyboardKeyKind.character, value: ','),
      backspaceKey,
      spaceKey,
      clearKey,
      enterKey,
    ],
  ];

  static final List<KeyboardKey> keys =
      rows.expand((row) => row).toList(growable: false);
  static int get keyCount => keys.length;

  int _selectedIndex = 0;
  int? _dwellIndex;
  int? _activatedIndex;
  DateTime? _dwellStarted;

  int get selectedIndex => _selectedIndex;
  KeyboardKey get selectedKey => keys[_selectedIndex];

  /// Moves the scan selection by [delta], wrapping around the grid.
  /// Returns true when the selection changed.
  bool moveSelection(int delta) {
    if (delta == 0 || keyCount == 0) return false;
    final next = (_selectedIndex + delta) % keyCount;
    return selectIndex(next < 0 ? next + keyCount : next);
  }

  bool selectIndex(int index) {
    if (index < 0 || index >= keyCount || index == _selectedIndex) return false;
    _selectedIndex = index;
    resetDwell();
    return true;
  }

  /// Returns 0..1 dwell progress on the currently selected key.
  double dwellProgress({
    required DateTime now,
    required int dwellMs,
  }) {
    final index = _selectedIndex;
    if (index != _dwellIndex) {
      _dwellIndex = index;
      _activatedIndex = null;
      _dwellStarted = now;
      return 0;
    }
    if (_activatedIndex == index) return 1.0;
    _dwellStarted ??= now;
    final elapsed = now.difference(_dwellStarted!).inMilliseconds;
    return (elapsed / dwellMs).clamp(0.0, 1.0);
  }

  /// Returns true once when dwell completes; waits for the selection to move
  /// away before the same key can activate again.
  bool shouldActivate({
    required DateTime now,
    required int dwellMs,
  }) {
    if (_activatedIndex == _selectedIndex) return false;
    final progress = dwellProgress(now: now, dwellMs: dwellMs);
    if (progress >= 1.0) {
      _activatedIndex = _selectedIndex;
      _dwellIndex = null;
      _dwellStarted = null;
      return true;
    }
    return false;
  }

  void resetDwell() {
    _dwellIndex = null;
    _activatedIndex = null;
    _dwellStarted = null;
  }

  /// Applies [key] to [buffer], returning the updated text buffer.
  static String applyKey(String buffer, KeyboardKey key) {
    switch (key.kind) {
      case KeyboardKeyKind.character:
      case KeyboardKeyKind.space:
        return buffer + key.value;
      case KeyboardKeyKind.backspace:
        return buffer.isEmpty ? '' : buffer.substring(0, buffer.length - 1);
      case KeyboardKeyKind.clear:
        return '';
      case KeyboardKeyKind.enter:
        return '$buffer\n';
    }
  }
}
