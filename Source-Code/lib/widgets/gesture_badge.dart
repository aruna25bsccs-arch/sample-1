import 'package:material_ui/material_ui.dart';

import '../models/gesture_event.dart';

class GestureBadge extends StatelessWidget {
  const GestureBadge({
    super.key,
    required this.label,
    this.active = false,
    this.icon = Icons.bolt_outlined,
  });

  final String label;
  final bool active;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: active ? scheme.primaryContainer : scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: active ? scheme.primary : scheme.outlineVariant,
          width: active ? 1.5 : 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: active ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: active
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

class GestureEventTile extends StatelessWidget {
  const GestureEventTile({super.key, required this.event});

  final GestureEvent event;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final time = '${event.timestamp.hour.toString().padLeft(2, '0')}:'
        '${event.timestamp.minute.toString().padLeft(2, '0')}:'
        '${event.timestamp.second.toString().padLeft(2, '0')}';
    return ListTile(
      dense: true,
      leading: CircleAvatar(
        backgroundColor: scheme.secondaryContainer,
        child: Icon(
          event.source == 'voice' ? Icons.mic_none : Icons.face_outlined,
          size: 18,
          color: scheme.onSecondaryContainer,
        ),
      ),
      title: Text(
        '${event.gesture.label} → ${event.action.label}',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text('${event.source} · ${(event.confidence * 100).round()}%'),
      trailing: Text(time, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}
