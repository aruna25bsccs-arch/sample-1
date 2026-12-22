import 'package:flutter/foundation.dart';

/// Facial / head signals recognized by the tracker.
enum GestureKind {
  neutral,
  headLeft,
  headRight,
  headUp,
  headDown,
  blink,
  doubleBlink,
  longBlink,
  smile,
}

/// Action executed by the app in response to a gesture or voice command.
enum TapfreeAction {
  move,
  tap,
  doubleTap,
  scrollUp,
  scrollDown,
  select,
  back,
  type,
  voice,
  pause,
}

extension GestureLabel on GestureKind {
  String get label {
    switch (this) {
      case GestureKind.neutral:
        return 'Neutral';
      case GestureKind.headLeft:
        return 'Head left';
      case GestureKind.headRight:
        return 'Head right';
      case GestureKind.headUp:
        return 'Head up';
      case GestureKind.headDown:
        return 'Head down';
      case GestureKind.blink:
        return 'Blink';
      case GestureKind.doubleBlink:
        return 'Double blink';
      case GestureKind.longBlink:
        return 'Long blink';
      case GestureKind.smile:
        return 'Smile';
    }
  }
}

extension ActionLabel on TapfreeAction {
  String get label {
    switch (this) {
      case TapfreeAction.move:
        return 'Move';
      case TapfreeAction.tap:
        return 'Tap';
      case TapfreeAction.doubleTap:
        return 'Double tap';
      case TapfreeAction.scrollUp:
        return 'Scroll up';
      case TapfreeAction.scrollDown:
        return 'Scroll down';
      case TapfreeAction.select:
        return 'Select';
      case TapfreeAction.back:
        return 'Back';
      case TapfreeAction.type:
        return 'Type';
      case TapfreeAction.voice:
        return 'Voice';
      case TapfreeAction.pause:
        return 'Pause';
    }
  }

  static TapfreeAction? fromName(String? name) {
    for (final value in TapfreeAction.values) {
      if (value.name == name) return value;
    }
    return null;
  }
}

@immutable
class GestureEvent {
  const GestureEvent({
    required this.gesture,
    required this.action,
    required this.confidence,
    required this.timestamp,
    this.source = 'camera',
  });

  final GestureKind gesture;
  final TapfreeAction action;
  final double confidence;
  final DateTime timestamp;
  final String source;

  Map<String, dynamic> toJson() => {
        'gesture': gesture.name,
        'action': action.name,
        'confidence': confidence,
        'timestamp': timestamp.toIso8601String(),
        'source': source,
      };

  factory GestureEvent.fromJson(Map<String, dynamic> json) {
    final gesture = GestureKind.values.cast<GestureKind?>().firstWhere(
          (g) => g?.name == json['gesture'],
          orElse: () => GestureKind.neutral,
        ) ?? GestureKind.neutral;
    final action = ActionLabel.fromName(json['action'] as String?) ??
        TapfreeAction.tap;
    return GestureEvent(
      gesture: gesture,
      action: action,
      confidence: ((json['confidence'] as num?) ?? 0).toDouble(),
      timestamp: DateTime.tryParse((json['timestamp'] as String?) ?? '') ??
          DateTime.now(),
      source: (json['source'] as String?) ?? 'camera',
    );
  }
}
