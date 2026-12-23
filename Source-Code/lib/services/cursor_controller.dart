import 'dart:ui';

/// Pure logic for dwell-to-activate cursor interactions.
class CursorController {
  String? _hoverId;
  DateTime? _hoverStarted;

  /// Returns progress 0..1 toward activation for [id], resetting when id changes.
  double dwellProgress({
    required String? id,
    required DateTime now,
    required int dwellMs,
  }) {
    if (id == null) {
      _hoverId = null;
      _hoverStarted = null;
      return 0;
    }
    if (id != _hoverId) {
      _hoverId = id;
      _hoverStarted = now;
      return 0;
    }
    _hoverStarted ??= now;
    final elapsed = now.difference(_hoverStarted!).inMilliseconds;
    return (elapsed / dwellMs).clamp(0.0, 1.0);
  }

  /// Returns true once when dwell completes, then resets so it will not repeat.
  bool shouldActivate({
    required String? id,
    required DateTime now,
    required int dwellMs,
  }) {
    final progress = dwellProgress(id: id, now: now, dwellMs: dwellMs);
    if (progress >= 1.0) {
      _hoverId = null;
      _hoverStarted = null;
      return true;
    }
    return false;
  }

  void reset() {
    _hoverId = null;
    _hoverStarted = null;
  }
}

/// A rectangular target in normalized coordinates (0..1).
class DwellTarget {
  const DwellTarget({
    required this.id,
    required this.label,
    required this.rect,
    this.actionName,
  });

  final String id;
  final String label;
  final Rect rect;
  final String? actionName;

  bool contains(Offset point) => rect.contains(point);
}

/// Finds which target contains the cursor (topmost by list order last wins).
DwellTarget? hitTestTarget(Offset cursor, List<DwellTarget> targets) {
  for (final target in targets.reversed) {
    if (target.contains(cursor)) return target;
  }
  return null;
}
