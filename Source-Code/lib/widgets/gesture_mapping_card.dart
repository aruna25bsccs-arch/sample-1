import 'package:material_ui/material_ui.dart';

import 'app_controller_scope.dart';

/// Shared editor for mapping facial gestures to hands-free actions.
class GestureMappingCard extends StatelessWidget {
  const GestureMappingCard({super.key});

  static const List<String> gestures = [
    'blink',
    'doubleBlink',
    'smile',
    'longBlink',
  ];

  static const List<(String, String)> actions = [
    ('tap', 'Tap'),
    ('doubleTap', 'Double tap'),
    ('select', 'Select'),
    ('scrollUp', 'Scroll up'),
    ('scrollDown', 'Scroll down'),
    ('back', 'Back'),
    ('pause', 'Pause'),
  ];

  static String gestureLabel(String gesture) {
    switch (gesture) {
      case 'blink':
        return 'Blink';
      case 'doubleBlink':
        return 'Double blink';
      case 'smile':
        return 'Smile';
      case 'longBlink':
        return 'Long blink';
      default:
        return gesture;
    }
  }

  static String actionLabel(String action) {
    for (final entry in actions) {
      if (entry.$1 == action) return entry.$2;
    }
    return action;
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Gesture mapping',
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(
              'Choose what each facial gesture does. Changes save offline.',
              style: text.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            ...gestures.map((gesture) {
              final value = controller.settings.gestureMapping[gesture] ?? 'tap';
              final label = gestureLabel(gesture);
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Tooltip(
                  message: '$label maps to ${actionLabel(value)}',
                  child: Row(
                    children: [
                      SizedBox(
                        width: 110,
                        child: Text(label,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      const Icon(Icons.arrow_forward, size: 16),
                      const SizedBox(width: 10),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: value,
                          decoration: const InputDecoration(isDense: true),
                          items: [
                            for (final entry in actions)
                              DropdownMenuItem(
                                  value: entry.$1, child: Text(entry.$2)),
                          ],
                          onChanged: (next) {
                            if (next != null) {
                              controller.setGestureMapping(gesture, next);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
