import 'package:material_ui/material_ui.dart';

import '../models/gesture_event.dart';
import '../state/app_controller.dart';
import '../widgets/app_controller_scope.dart';
import '../widgets/camera_preview.dart';
import '../widgets/gesture_badge.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final signals = controller.faceSignals;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Hands-free control',
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          'Move your head to aim, blink to tap, smile to select.',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        CameraTrackingPreview(
          controller: controller,
          cameraController: controller.cameraController,
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      controller.isTracking
                          ? Icons.videocam
                          : Icons.videocam_off_outlined,
                      color: controller.isTracking
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        controller.cameraStatus.label,
                        style: text.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    GestureBadge(
                      label: controller.isTracking ? 'LIVE' : 'OFF',
                      active: controller.isTracking,
                      icon: controller.isTracking
                          ? Icons.radio_button_checked
                          : Icons.pause_circle_outline,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(controller.cameraMessage, style: text.bodyMedium),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => controller.toggleTracking(),
                        icon: Icon(controller.isTracking
                            ? Icons.pause
                            : Icons.play_arrow),
                        label: Text(controller.isTracking
                            ? 'Pause tracking'
                            : 'Start tracking'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: controller.isTracking
                            ? () => controller.calibrate()
                            : null,
                        icon: const Icon(Icons.center_focus_strong_outlined),
                        label: const Text('Calibrate'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  value: controller.settings.demoMode,
                  onChanged: (v) => controller.setDemoMode(v),
                  title: const Text('Demo mode (no camera)'),
                  subtitle:
                      const Text('Simulated face signals for testing'),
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
                Text('Live tracking HUD',
                    style:
                        text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    GestureBadge(
                      label: 'Head: ${_headDirection(controller)}',
                      icon: Icons.open_with,
                      active:
                          controller.lastGesture == GestureKind.headLeft ||
                              controller.lastGesture == GestureKind.headRight ||
                              controller.lastGesture == GestureKind.headUp ||
                              controller.lastGesture == GestureKind.headDown,
                    ),
                    GestureBadge(
                      label: 'Blink: ${(signals.blinkScore * 100).round()}%',
                      icon: Icons.visibility,
                      active: signals.isBlink(controller.settings.blinkThreshold),
                    ),
                    GestureBadge(
                      label: 'Smile: ${(signals.smileScore * 100).round()}%',
                      icon: Icons.sentiment_satisfied_alt_outlined,
                      active:
                          signals.isSmile(controller.settings.smileThreshold),
                    ),
                    GestureBadge(
                      label: 'Last: ${controller.lastGesture.label}',
                      icon: Icons.bolt_outlined,
                      active: controller.lastGesture != GestureKind.neutral,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _metricRow(context, 'Cursor X', controller.cursor.dx),
                const SizedBox(height: 8),
                _metricRow(context, 'Cursor Y', controller.cursor.dy),
                const SizedBox(height: 8),
                _metricRow(context, 'Confidence', signals.confidence),
                const SizedBox(height: 8),
                Text(
                  signals.faceDetected
                      ? 'Face detected. Center your head and tap Calibrate for best accuracy.'
                      : 'No face detected yet. Use good lighting or enable Demo mode.',
                  style:
                      text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Recent gestures',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Card(
          child: controller.events.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(Icons.face_outlined,
                          size: 36, color: scheme.onSurfaceVariant),
                      const SizedBox(height: 8),
                      Text(
                        'No gestures recorded yet.',
                        style: text.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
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

  static String _headDirection(AppController controller) {
    final cal = controller.calibration;
    if (cal == null) return 'uncalibrated';
    final dx = controller.faceSignals.centroid.dx - cal.neutralX;
    final dy = controller.faceSignals.centroid.dy - cal.neutralY;
    final dz = controller.settings.deadZone;
    if (dx.abs() < dz && dy.abs() < dz) return 'center';
    if (dx.abs() > dy.abs()) return dx < 0 ? 'left' : 'right';
    return dy < 0 ? 'up' : 'down';
  }

  static Widget _metricRow(BuildContext context, String label, double value) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        SizedBox(width: 84, child: Text(label)),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: value.clamp(0.0, 1.0),
              minHeight: 8,
              color: scheme.primary,
              backgroundColor: scheme.primary.withValues(alpha: 0.12),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 42,
          child: Text('${(value * 100).round()}%',
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.labelSmall),
        ),
      ],
    );
  }
}
