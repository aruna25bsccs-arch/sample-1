import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/gesture_event.dart';
import '../state/app_controller.dart';
import '../widgets/app_controller_scope.dart';
import '../widgets/gesture_badge.dart';

class ControlScreen extends StatelessWidget {
  const ControlScreen({super.key});

  static const _targets = <_PadTarget>[
    _PadTarget('tap', 'Tap', Icons.touch_app, Rect.fromLTWH(0.06, 0.08, 0.26, 0.22), TapfreeAction.tap),
    _PadTarget('double', 'Double tap', Icons.ads_click, Rect.fromLTWH(0.37, 0.08, 0.26, 0.22), TapfreeAction.doubleTap),
    _PadTarget('select', 'Select', Icons.check_circle_outline, Rect.fromLTWH(0.68, 0.08, 0.26, 0.22), TapfreeAction.select),
    _PadTarget('scroll_up', 'Scroll up', Icons.arrow_upward, Rect.fromLTWH(0.06, 0.40, 0.26, 0.22), TapfreeAction.scrollUp),
    _PadTarget('scroll_down', 'Scroll down', Icons.arrow_downward, Rect.fromLTWH(0.37, 0.40, 0.26, 0.22), TapfreeAction.scrollDown),
    _PadTarget('back', 'Back', Icons.arrow_back, Rect.fromLTWH(0.68, 0.40, 0.26, 0.22), TapfreeAction.back),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Cursor & gestures',
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          'Head movement guides the cursor. Dwell on a target or use a mapped gesture to activate it.',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Virtual cursor pad',
                          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    GestureBadge(
                      label: controller.isTracking ? 'Tracking' : 'Paused',
                      active: controller.isTracking,
                      icon: controller.isTracking ? Icons.visibility : Icons.pause_circle_outline,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _CursorPad(controller: controller, targets: _targets),
                const SizedBox(height: 10),
                Text(
                  'Cursor: ${(controller.cursor.dx * 100).round()}%, ${(controller.cursor.dy * 100).round()}%  '
                  '•  Dwell: ${(controller.dwellProgress * 100).round()}%  '
                  '•  Hover: ${controller.hoveredTargetId ?? 'none'}',
                  style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () => controller.toggleTracking(),
                      icon: Icon(controller.isTracking ? Icons.pause : Icons.play_arrow),
                      label: Text(controller.isTracking ? 'Pause' : 'Start tracking'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => controller.setCursor(const Offset(0.5, 0.5)),
                      icon: const Icon(Icons.my_location),
                      label: const Text('Center cursor'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Gesture mapping',
                    style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                ...['blink', 'doubleBlink', 'smile', 'longBlink'].map((g) {
                  final value = controller.settings.gestureMapping[g] ?? 'tap';
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        SizedBox(width: 110, child: Text(_gestureLabel(g), style: const TextStyle(fontWeight: FontWeight.w600))),
                        const Icon(Icons.arrow_forward, size: 16),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: value,
                            decoration: const InputDecoration(isDense: true),
                            items: const [
                              DropdownMenuItem(value: 'tap', child: Text('Tap')),
                              DropdownMenuItem(value: 'doubleTap', child: Text('Double tap')),
                              DropdownMenuItem(value: 'select', child: Text('Select')),
                              DropdownMenuItem(value: 'scrollUp', child: Text('Scroll up')),
                              DropdownMenuItem(value: 'scrollDown', child: Text('Scroll down')),
                              DropdownMenuItem(value: 'back', child: Text('Back')),
                              DropdownMenuItem(value: 'pause', child: Text('Pause')),
                            ],
                            onChanged: (next) {
                              if (next == null) return;
                              controller.updateSettings((s) {
                                final map = Map<String, String>.from(s.gestureMapping);
                                map[g] = next;
                                return s.copyWith(gestureMapping: map);
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text('Gesture history',
                  style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
            TextButton(onPressed: controller.events.isEmpty ? null : controller.clearEvents, child: const Text('Clear')),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          child: controller.events.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: Text('Gesture events will appear here.')),
                )
              : Column(
                  children: controller.events
                      .take(10)
                      .map((event) => GestureEventTile(event: event))
                      .toList(),
                ),
        ),
      ],
    );
  }

  static String _gestureLabel(String key) {
    switch (key) {
      case 'blink': return 'Blink';
      case 'doubleBlink': return 'Double blink';
      case 'smile': return 'Smile';
      case 'longBlink': return 'Long blink';
      default: return key;
    }
  }
}

class _PadTarget {
  const _PadTarget(this.id, this.label, this.icon, this.rect, this.action);
  final String id;
  final String label;
  final IconData icon;
  final Rect rect;
  final TapfreeAction action;
}

class _CursorPad extends StatefulWidget {
  const _CursorPad({required this.controller, required this.targets});
  final AppController controller;
  final List<_PadTarget> targets;

  @override
  State<_CursorPad> createState() => _CursorPadState();
}

class _CursorPadState extends State<_CursorPad> {
  Timer? _dwellTimer;
  String? _hoveredId;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(_CursorPad oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTimer();
  }

  void _syncTimer() {
    if (widget.controller.isTracking) {
      _dwellTimer ??= Timer.periodic(const Duration(milliseconds: 60), (_) {
        if (mounted) widget.controller.updateDwell(_hoveredId);
      });
    } else {
      _dwellTimer?.cancel();
      _dwellTimer = null;
    }
  }

  @override
  void dispose() {
    _dwellTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final scheme = Theme.of(context).colorScheme;
    _syncTimer();
    return AspectRatio(
      aspectRatio: 1.25,
      child: LayoutBuilder(builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final cursorPx = Offset(controller.cursor.dx * size.width, controller.cursor.dy * size.height);
        _PadTarget? hovered;
        for (final t in widget.targets) {
          final r = Rect.fromLTWH(t.rect.left * size.width, t.rect.top * size.height, t.rect.width * size.width, t.rect.height * size.height);
          if (r.contains(cursorPx)) { hovered = t; break; }
        }
        _hoveredId = controller.isTracking ? hovered?.id : null;
        // Schedule dwell update after build to avoid notify during build.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) controller.updateDwell(_hoveredId);
        });

        return Container(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Stack(
            children: [
              for (final t in widget.targets)
                Positioned(
                  left: t.rect.left * size.width,
                  top: t.rect.top * size.height,
                  width: t.rect.width * size.width,
                  height: t.rect.height * size.height,
                  child: _TargetTile(
                    target: t,
                    hovered: controller.hoveredTargetId == t.id,
                    dwellProgress: controller.hoveredTargetId == t.id ? controller.dwellProgress : 0,
                    onTap: () => controller.performAction(t.action, source: 'manual'),
                  ),
                ),
              // cursor
              Positioned(
                left: (controller.cursor.dx * size.width) - 18,
                top: (controller.cursor.dy * size.height) - 18,
                child: IgnorePointer(
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Stack(alignment: Alignment.center, children: [
                      CircularProgressIndicator(
                        value: controller.dwellProgress,
                        strokeWidth: 3,
                        backgroundColor: scheme.surface.withValues(alpha: 0.7),
                      ),
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: scheme.onPrimary, width: 2),
                          boxShadow: [BoxShadow(color: scheme.primary.withValues(alpha: 0.4), blurRadius: 8)],
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _TargetTile extends StatelessWidget {
  const _TargetTile({required this.target, required this.hovered, required this.dwellProgress, required this.onTap});
  final _PadTarget target;
  final bool hovered;
  final double dwellProgress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: hovered ? scheme.primaryContainer : scheme.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: hovered ? scheme.primary : scheme.outlineVariant, width: hovered ? 2 : 1),
          ),
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(target.icon, color: hovered ? scheme.onPrimaryContainer : scheme.primary),
              const SizedBox(height: 6),
              Text(target.label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600, color: hovered ? scheme.onPrimaryContainer : scheme.onSurface)),
              if (hovered) ...[
                const SizedBox(height: 6),
                LinearProgressIndicator(value: dwellProgress, minHeight: 4),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
