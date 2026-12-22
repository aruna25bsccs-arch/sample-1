import 'package:material_ui/material_ui.dart';

import '../widgets/app_controller_scope.dart';
import '../widgets/sensitivity_slider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final settings = controller.settings;
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Settings', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          'Tune tracking to your movement range and comfort.',
          style: text.bodyMedium?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                SensitivitySlider(
                  label: 'Head sensitivity',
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
                  label: 'Dwell time',
                  value: settings.dwellMs.toDouble(),
                  min: 400,
                  max: 2000,
                  divisions: 16,
                  valueFormatter: (v) => '${v.round()} ms',
                  onChanged: (v) => controller.updateSettings(
                    (s) => s.copyWith(dwellMs: v.round()),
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
            child: Text(
              'Calibration, blink/smile thresholds, gesture mapping, theme and accessibility options arrive in M6.',
              style: text.bodyMedium,
            ),
          ),
        ),
      ],
    );
  }
}
