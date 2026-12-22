import 'package:material_ui/material_ui.dart';

import '../widgets/app_controller_scope.dart';
import '../widgets/gesture_badge.dart';

class ControlScreen extends StatelessWidget {
  const ControlScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Cursor & gestures', style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          'Head movement guides the cursor; dwell or blink to activate.',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.center_focus_strong_outlined, size: 44, color: scheme.primary),
                        const SizedBox(height: 8),
                        Text('Virtual cursor pad', style: text.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Interactive dwell targets arrive in M3',
                          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  children: const [
                    GestureBadge(label: 'Head ← → ↑ ↓', icon: Icons.expand_more),
                    GestureBadge(label: 'Blink = Tap', icon: Icons.touch_app_outlined),
                    GestureBadge(label: 'Smile = Select', icon: Icons.sentiment_satisfied_alt_outlined),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Gesture history', style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Card(
          child: controller.events.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: Text('Gesture events will appear here.')),
                )
              : Column(
                  children: controller.events
                      .take(8)
                      .map((event) => GestureEventTile(event: event))
                      .toList(),
                ),
        ),
      ],
    );
  }
}
