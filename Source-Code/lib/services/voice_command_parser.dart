import '../models/gesture_event.dart';

/// Recognized action from a spoken or manually entered voice command.
enum VoiceCommandKind {
  tap,
  doubleTap,
  select,
  scrollUp,
  scrollDown,
  back,
  clear,
  pause,
  type,
  unknown,
}

/// Result of parsing a single voice command phrase.
class VoiceCommand {
  const VoiceCommand({
    required this.kind,
    required this.spokenText,
    this.typedText,
  });

  final VoiceCommandKind kind;
  final String spokenText;
  final String? typedText;

  bool get recognized => kind != VoiceCommandKind.unknown;

  TapfreeAction? get action => switch (kind) {
        VoiceCommandKind.tap => TapfreeAction.tap,
        VoiceCommandKind.doubleTap => TapfreeAction.doubleTap,
        VoiceCommandKind.select => TapfreeAction.select,
        VoiceCommandKind.scrollUp => TapfreeAction.scrollUp,
        VoiceCommandKind.scrollDown => TapfreeAction.scrollDown,
        VoiceCommandKind.back => TapfreeAction.back,
        VoiceCommandKind.clear => TapfreeAction.back,
        VoiceCommandKind.pause => TapfreeAction.pause,
        VoiceCommandKind.type => TapfreeAction.type,
        VoiceCommandKind.unknown => null,
      };

  String get summary => switch (kind) {
        VoiceCommandKind.tap => 'Tap',
        VoiceCommandKind.doubleTap => 'Double tap',
        VoiceCommandKind.select => 'Select',
        VoiceCommandKind.scrollUp => 'Scroll up',
        VoiceCommandKind.scrollDown => 'Scroll down',
        VoiceCommandKind.back => 'Backspace',
        VoiceCommandKind.clear => 'Clear text',
        VoiceCommandKind.pause => 'Pause tracking',
        VoiceCommandKind.type => 'Type "$typedText"',
        VoiceCommandKind.unknown => 'Unrecognized command',
      };
}

/// Normalizes and interprets short hands-free voice commands offline.
///
/// Supported phrases: "tap", "double tap", "select", "scroll up", "scroll down",
/// "back", "clear", "pause", and "type" followed by text. An optional wake word
/// ("tapfree" or "hey tapfree") is ignored.
VoiceCommand parseVoiceCommand(String input) {
  final spoken = input.trim();
  var phrase = spoken
      .toLowerCase()
      .replaceAll(RegExp(r"[^a-z0-9\s']"), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  for (final wakeWord in const ['hey tapfree ', 'ok tapfree ', 'tapfree ']) {
    if (phrase.startsWith(wakeWord)) {
      phrase = phrase.substring(wakeWord.length).trim();
      break;
    }
  }

  VoiceCommand kind(VoiceCommandKind value) =>
      VoiceCommand(kind: value, spokenText: spoken);

  if (phrase == 'double tap' || phrase == 'double click') {
    return kind(VoiceCommandKind.doubleTap);
  }
  if (phrase.startsWith('type ')) {
    final text = phrase.substring(5).trim();
    if (text.isEmpty) return kind(VoiceCommandKind.unknown);
    return VoiceCommand(
      kind: VoiceCommandKind.type,
      spokenText: spoken,
      typedText: text,
    );
  }
  if (phrase.startsWith('write ')) {
    final text = phrase.substring(6).trim();
    if (text.isEmpty) return kind(VoiceCommandKind.unknown);
    return VoiceCommand(
      kind: VoiceCommandKind.type,
      spokenText: spoken,
      typedText: text,
    );
  }
  if (phrase == 'scroll up' ||
      phrase == 'move up' ||
      phrase == 'go up' ||
      phrase == 'up') {
    return kind(VoiceCommandKind.scrollUp);
  }
  if (phrase == 'scroll down' ||
      phrase == 'move down' ||
      phrase == 'go down' ||
      phrase == 'down') {
    return kind(VoiceCommandKind.scrollDown);
  }
  if (phrase == 'back' ||
      phrase == 'go back' ||
      phrase == 'backspace' ||
      phrase == 'delete' ||
      phrase == 'erase') {
    return kind(VoiceCommandKind.back);
  }
  if (phrase == 'clear' ||
      phrase == 'clear text' ||
      phrase == 'clear all' ||
      phrase == 'clear buffer' ||
      phrase == 'erase all') {
    return kind(VoiceCommandKind.clear);
  }
  if (phrase == 'pause' ||
      phrase == 'stop' ||
      phrase == 'pause tracking' ||
      phrase == 'stop tracking') {
    return kind(VoiceCommandKind.pause);
  }
  if (phrase == 'tap' || phrase == 'click' || phrase == 'press') {
    return kind(VoiceCommandKind.tap);
  }
  if (phrase == 'select' || phrase == 'choose' || phrase == 'enter') {
    return kind(VoiceCommandKind.select);
  }
  return kind(VoiceCommandKind.unknown);
}
