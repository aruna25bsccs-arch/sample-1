import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import '../widgets/app_controller_scope.dart';
import '../widgets/gesture_badge.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Hands-free control', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          'Move your head to aim, blink to tap, smile to select.',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      controller.isTracking ? Icons.videocam : Icons.videocam_off_outlined,
                      color: controller.isTracking ? scheme.primary : scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        controller.cameraStatus.label,
                        style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    GestureBadge(
                      label: controller.isTracking ? 'LIVE' : 'OFF',
                      active: controller.isTracking,
                      icon: controller.isTracking ? Icons.radio_button_checked : Icons.pause_circle_outline,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(controller.cameraMessage, style: text.bodyMedium),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => controller.setCameraStatus(
                    controller.isTracking ? CameraStatus.idle : CameraStatus.initializing,
                  ),
                  icon: Icon(controller.isTracking ? Icons.pause : Icons.play_arrow),
                  label: Text(controller.isTracking ? 'Pause tracking' : 'Start tracking'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            GestureBadge(label: 'Blink → ${controller.settings.gestureMapping['blink'] ?? 'tap'}', icon: Icons.visibility),
            GestureBadge(label: 'Smile → ${controller.settings.gestureMapping['smile'] ?? 'select'}', icon: Icons.sentiment_satisfied_alt_outlined),
            GestureBadge(label: 'Dwell ${controller.settings.dwellMs} ms', icon: Icons.timer_outlined),
          ],
        ),
        const SizedBox(height: 16),
        Text('Recent gestures', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Card(
          child: controller.events.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(Icons.face_outlined, size: 36, color: scheme.onSurfaceVariant),
                      const SizedBox(height: 8),
                      Text(
                        'No gestures recorded yet.',
                        style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: controller.events
                      .take(5)
                      .map((event) => GestureEventTile(event: event))
                      .toList(),
                ),
        ),
      ],
    );
  }
}
