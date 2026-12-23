import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/keyboard_controller.dart';
import '../state/app_controller.dart';
import '../widgets/app_controller_scope.dart';
import '../widgets/gesture_badge.dart';

class KeyboardScreen extends StatefulWidget {
  const KeyboardScreen({super.key});

  @override
  State<KeyboardScreen> createState() => _KeyboardScreenState();
}

class _KeyboardScreenState extends State<KeyboardScreen> {
  Timer? _dwellTimer;

  @override
  void dispose() {
    _dwellTimer?.cancel();
    super.dispose();
  }

  void _syncTimer(AppController controller) {
    final active = controller.isTracking && controller.tabIndex == 2;
    if (active) {
      _dwellTimer ??= Timer.periodic(const Duration(milliseconds: 60), (_) {
        if (!mounted) return;
        final current = AppControllerScope.of(context);
        if (!current.isTracking || current.tabIndex != 2) return;
        current.updateKeyboardDwell(active: true, now: DateTime.now());
      });
    } else {
      _dwellTimer?.cancel();
      _dwellTimer = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    _syncTimer(controller);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final selected = controller.keyboardSelectedKey;
    final dwell = controller.keyboardDwellProgress;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Hands-free typing',
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          'Move your head to scan keys, then dwell or blink to type.',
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
                      child: Text('How it works',
                          style: text.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    GestureBadge(
                      label: controller.isTracking ? 'Scanning' : 'Paused',
                      active: controller.isTracking,
                      icon: controller.isTracking
                          ? Icons.visibility
                          : Icons.pause_circle_outline,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _step(context, '1', 'Move head left, right, up or down to highlight a key.'),
                const SizedBox(height: 6),
                _step(context, '2', 'Hold on the key to dwell (${controller.settings.dwellMs} ms) or blink to type it.'),
                const SizedBox(height: 6),
                _step(context, '3', 'Use Backspace, Space, Clear and Enter on the bottom row.'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () => controller.toggleTracking(),
                      icon: Icon(controller.isTracking
                          ? Icons.pause
                          : Icons.play_arrow),
                      label: Text(controller.isTracking
                          ? 'Pause tracking'
                          : 'Start tracking'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => controller.keyboardController.selectIndex(0),
                      icon: const Icon(Icons.first_page),
                      label: const Text('Reset scan'),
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
                Row(
                  children: [
                    Expanded(
                      child: Text('Text buffer',
                          style: text.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    GestureBadge(
                      label: 'Saved offline',
                      icon: Icons.cloud_off_outlined,
                      active: false,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 96),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Text(
                    controller.draft.isEmpty
                        ? 'Start typing hands-free…'
                        : controller.draft,
                    style: text.bodyLarge?.copyWith(
                      color: controller.draft.isEmpty
                          ? scheme.onSurfaceVariant
                          : scheme.onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Text('${controller.draft.length} characters',
                        style: text.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                    const Spacer(),
                    Text(
                      'Selected: ${selected.label} · Dwell ${(dwell * 100).round()}%',
                      style: text.bodySmall
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final key in const [
                      KeyboardController.backspaceKey,
                      KeyboardController.spaceKey,
                      KeyboardController.clearKey,
                      KeyboardController.enterKey,
                    ])
                      OutlinedButton.icon(
                        onPressed: () =>
                            controller.typeKey(key, source: 'manual'),
                        icon: Icon(_iconFor(key.kind), size: 18),
                        label: Text(key.label),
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
                Row(
                  children: [
                    Expanded(
                      child: Text('Head-scanned keyboard',
                          style: text.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    Icon(Icons.keyboard_alt_outlined,
                        color: scheme.onSurfaceVariant),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Highlighted key: ${selected.label}. Tap any key to type manually.',
                  style: text.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final width = constraints.maxWidth;
                    final tileHeight = width < 360 ? 48.0 : 54.0;
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: KeyboardController.keyCount,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: KeyboardController.columns,
                        mainAxisExtent: tileHeight,
                        crossAxisSpacing: 6,
                        mainAxisSpacing: 6,
                      ),
                      itemBuilder: (context, index) {
                        final key = KeyboardController.keys[index];
                        final isSelected =
                            controller.keyboardSelectedIndex == index;
                        return _ScanKeyTile(
                          keyData: key,
                          selected: isSelected,
                          dwellProgress: isSelected ? dwell : 0,
                          onTap: () =>
                              controller.typeKey(key, source: 'manual'),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 10),
                Text(
                  'Tip: enable Demo mode on Home to test scanning without a camera.',
                  style: text.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static Widget _step(BuildContext context, String number, String label) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: scheme.primaryContainer,
          child: Text(number,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  )),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }

  static IconData _iconFor(KeyboardKeyKind kind) {
    switch (kind) {
      case KeyboardKeyKind.backspace:
        return Icons.backspace_outlined;
      case KeyboardKeyKind.space:
        return Icons.space_bar;
      case KeyboardKeyKind.clear:
        return Icons.delete_sweep_outlined;
      case KeyboardKeyKind.enter:
        return Icons.keyboard_return;
      case KeyboardKeyKind.character:
        return Icons.keyboard_outlined;
    }
  }
}

class _ScanKeyTile extends StatelessWidget {
  const _ScanKeyTile({
    required this.keyData,
    required this.selected,
    required this.dwellProgress,
    required this.onTap,
  });

  final KeyboardKey keyData;
  final bool selected;
  final double dwellProgress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = selected
        ? scheme.primaryContainer
        : keyData.isControl
            ? scheme.secondaryContainer
            : scheme.surfaceContainerLow;
    final foreground = selected
        ? scheme.onPrimaryContainer
        : keyData.isControl
            ? scheme.onSecondaryContainer
            : scheme.onSurface;

    return Material(
      color: background,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        keyData.label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontWeight: selected || keyData.isControl
                              ? FontWeight.w700
                              : FontWeight.w600,
                          fontSize: keyData.isControl ? 13 : 18,
                          color: foreground,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (selected)
                LinearProgressIndicator(
                  value: dwellProgress,
                  minHeight: 4,
                  color: scheme.primary,
                  backgroundColor: scheme.primary.withValues(alpha: 0.15),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
