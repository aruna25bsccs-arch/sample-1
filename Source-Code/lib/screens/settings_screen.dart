import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../widgets/app_controller_scope.dart';
import '../widgets/gesture_mapping_card.dart';
import '../widgets/sensitivity_slider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static String _formatTime(DateTime value) {
    final local = value.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day-$month $hour:$minute';
  }

  Future<void> _confirmRestoreDefaults(BuildContext context) {
    final controller = AppControllerScope.of(context);
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Restore defaults?'),
        content: const Text(
          'This resets sensitivity, thresholds, gesture mapping and calibration stored on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              unawaited(controller.resetSettings());
            },
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final settings = controller.settings;
    final calibration = controller.calibration;
    final canCalibrate =
        controller.isTracking && controller.faceSignals.faceDetected;
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Settings',
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          'Tune tracking to your movement range and comfort.',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tracking & sensitivity',
                    style:
                        text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                SensitivitySlider(
                  label: 'Head sensitivity',
                  description: 'How strongly head movement moves the cursor.',
                  value: settings.headSensitivity,
                  min: 0.4,
                  max: 2.5,
                  divisions: 21,
                  valueFormatter: (v) => '${v.toStringAsFixed(1)}x',
                  onChanged: (v) => controller.updateSettings(
                    (s) => s.copyWith(headSensitivity: v),
                  ),
                ),
                SensitivitySlider(
                  label: 'Cursor speed',
                  value: settings.cursorSpeed,
                  min: 0.4,
                  max: 2.5,
                  divisions: 21,
                  valueFormatter: (v) => '${v.toStringAsFixed(1)}x',
                  onChanged: (v) => controller.updateSettings(
                    (s) => s.copyWith(cursorSpeed: v),
                  ),
                ),
                SensitivitySlider(
                  label: 'Smoothing',
                  description: 'Higher values reduce jitter from camera noise.',
                  value: settings.smoothing,
                  min: 0.0,
                  max: 0.9,
                  divisions: 9,
                  valueFormatter: (v) => v.toStringAsFixed(1),
                  onChanged: (v) => controller.updateSettings(
                    (s) => s.copyWith(smoothing: v),
                  ),
                ),
                SensitivitySlider(
                  label: 'Neutral dead zone',
                  description: 'Small head movements ignored near the neutral pose.',
                  value: settings.deadZone,
                  min: 0.0,
                  max: 0.25,
                  divisions: 10,
                  valueFormatter: (v) => '${(v * 100).round()}%',
                  onChanged: (v) => controller.updateSettings(
                    (s) => s.copyWith(deadZone: v),
                  ),
                ),
                SensitivitySlider(
                  label: 'Dwell time',
                  description: 'How long to hold the cursor on a target to activate it.',
                  value: settings.dwellMs.toDouble(),
                  min: 400,
                  max: 2000,
                  divisions: 16,
                  valueFormatter: (v) => '${v.round()} ms',
                  onChanged: (v) => controller.updateSettings(
                    (s) => s.copyWith(dwellMs: v.round()),
                  ),
                ),
                SensitivitySlider(
                  label: 'Scroll step',
                  value: settings.scrollStep,
                  min: 40,
                  max: 300,
                  divisions: 13,
                  valueFormatter: (v) => '${v.round()} px',
                  onChanged: (v) => controller.updateSettings(
                    (s) => s.copyWith(scrollStep: v),
                  ),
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
                Text('Gesture thresholds',
                    style:
                        text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                SensitivitySlider(
                  label: 'Blink threshold',
                  description: 'Lower values detect lighter eye closures.',
                  value: settings.blinkThreshold,
                  min: 0.15,
                  max: 0.85,
                  divisions: 14,
                  valueFormatter: (v) => v.toStringAsFixed(2),
                  onChanged: (v) => controller.updateSettings(
                    (s) => s.copyWith(blinkThreshold: v),
                  ),
                ),
                SensitivitySlider(
                  label: 'Smile threshold',
                  description: 'Lower values detect smaller smiles.',
                  value: settings.smileThreshold,
                  min: 0.25,
                  max: 0.90,
                  divisions: 13,
                  valueFormatter: (v) => v.toStringAsFixed(2),
                  onChanged: (v) => controller.updateSettings(
                    (s) => s.copyWith(smileThreshold: v),
                  ),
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
                Text('Calibration',
                    style:
                        text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(
                  calibration == null
                      ? 'Not calibrated yet. Start tracking, face the camera straight on, then calibrate your neutral pose.'
                      : 'Neutral: ${(calibration.neutralX * 100).round()}%, ${(calibration.neutralY * 100).round()}%  •  '
                          'Blink baseline: ${calibration.baselineBlink.toStringAsFixed(2)}  •  '
                          'Smile baseline: ${calibration.baselineSmile.toStringAsFixed(2)}\n'
                          'Last calibrated: ${_formatTime(calibration.calibratedAt)}',
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: canCalibrate
                          ? () => unawaited(controller.calibrate())
                          : null,
                      icon: const Icon(Icons.center_focus_strong_outlined),
                      label: const Text('Calibrate neutral pose'),
                    ),
                    OutlinedButton.icon(
                      onPressed: calibration == null
                          ? null
                          : () => unawaited(controller.resetCalibration()),
                      icon: const Icon(Icons.restart_alt),
                      label: const Text('Reset calibration'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  controller.cameraMessage,
                  style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const GestureMappingCard(),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Appearance & accessibility',
                    style:
                        text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                Text('Theme',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('System'),
                      icon: Icon(Icons.brightness_auto),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('Light'),
                      icon: Icon(Icons.light_mode),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('Dark'),
                      icon: Icon(Icons.dark_mode),
                    ),
                  ],
                  selected: {settings.themeMode},
                  onSelectionChanged: (next) {
                    if (next.isEmpty) return;
                    controller.updateSettings(
                      (s) => s.copyWith(themeMode: next.first),
                    );
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('High contrast'),
                  subtitle:
                      const Text('Stronger borders, focus rings and slider tracks'),
                  value: settings.highContrast,
                  onChanged: (v) => controller.updateSettings(
                    (s) => s.copyWith(highContrast: v),
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Voice backup'),
                  subtitle: const Text('Allow spoken commands alongside camera control'),
                  value: settings.voiceBackupEnabled,
                  onChanged: (v) => controller.updateSettings(
                    (s) => s.copyWith(voiceBackupEnabled: v),
                  ),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Demo mode (no camera)'),
                  subtitle: const Text('Simulated face signals for testing'),
                  value: settings.demoMode,
                  onChanged: (v) => controller.setDemoMode(v),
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
                Text('Reset',
                    style:
                        text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(
                  'Restore all sensitivity, mapping and appearance options to their defaults.',
                  style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _confirmRestoreDefaults(context),
                  icon: const Icon(Icons.settings_backup_restore),
                  label: const Text('Restore defaults'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
