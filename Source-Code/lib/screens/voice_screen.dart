import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../state/app_controller.dart';
import '../widgets/app_controller_scope.dart';
import '../widgets/gesture_badge.dart';

class VoiceScreen extends StatefulWidget {
  const VoiceScreen({super.key});

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends State<VoiceScreen> {
  final TextEditingController _dictationController = TextEditingController();

  static const List<_CommandChip> _commands = [
    _CommandChip('tap', 'Tap', Icons.touch_app),
    _CommandChip('double tap', 'Double tap', Icons.ads_click),
    _CommandChip('select', 'Select', Icons.check_circle_outline),
    _CommandChip('scroll up', 'Scroll up', Icons.arrow_upward),
    _CommandChip('scroll down', 'Scroll down', Icons.arrow_downward),
    _CommandChip('back', 'Backspace', Icons.backspace_outlined),
    _CommandChip('clear text', 'Clear text', Icons.delete_sweep_outlined),
    _CommandChip('pause', 'Pause', Icons.pause_circle_outline),
  ];

  @override
  void dispose() {
    _dictationController.dispose();
    super.dispose();
  }

  void _submitDictation(AppController controller) {
    final text = _dictationController.text.trim();
    if (text.isEmpty) return;
    controller.submitVoiceCommand('type $text', source: 'manual');
    _dictationController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppControllerScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final canListen = controller.settings.voiceBackupEnabled &&
        controller.voiceAvailable;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Voice backup',
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          'Speak commands when camera tracking is difficult, or use the offline command pad.',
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
                    Icon(
                      controller.voiceListening
                          ? Icons.mic
                          : controller.settings.voiceBackupEnabled
                              ? Icons.mic_none_outlined
                              : Icons.mic_off_outlined,
                      color: controller.voiceListening
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                      size: 30,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        controller.voiceListening
                            ? 'Listening for a command'
                            : controller.settings.voiceBackupEnabled
                                ? 'Voice backup enabled'
                                : 'Voice backup disabled',
                        style: text.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    GestureBadge(
                      label: controller.voiceListening
                          ? 'Listening'
                          : controller.voiceAvailable
                              ? 'Ready'
                              : 'Offline pad',
                      active: controller.voiceListening,
                      icon: controller.voiceListening
                          ? Icons.graphic_eq
                          : Icons.mic_off_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Enable voice backup'),
                  subtitle: const Text(
                      'Allow live speech commands alongside camera control'),
                  value: controller.settings.voiceBackupEnabled,
                  onChanged: (value) => controller.updateSettings(
                      (s) => s.copyWith(voiceBackupEnabled: value)),
                ),
                const SizedBox(height: 4),
                Text(
                  controller.voiceStatus,
                  style: text.bodyMedium?.copyWith(
                    color: controller.voiceListening
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                    fontWeight: controller.voiceListening
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
                if (controller.voiceTranscript.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Heard: "${controller.voiceTranscript}"',
                      style: text.bodyMedium,
                    ),
                  ),
                ],
                if (controller.lastVoiceCommand != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Last command: ${controller.lastVoiceCommand}',
                    style: text.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: 16),
                Center(
                  child: SizedBox(
                    width: 240,
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: controller.voiceListening
                          ? controller.stopVoiceListening
                          : canListen
                              ? () =>
                                  unawaited(controller.startVoiceListening())
                              : null,
                      icon: Icon(
                          controller.voiceListening ? Icons.stop : Icons.mic),
                      label: Text(controller.voiceListening
                          ? 'Stop listening'
                          : 'Start listening'),
                    ),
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
                Text('How it works',
                    style:
                        text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(
                  '1. Tap Start listening, then say "tap", "scroll down", "back", "clear", "pause" or "type hello".\n'
                  '2. Say "type" followed by words to add them to your text buffer.\n'
                  '3. No microphone or internet? Use the offline command pad below.',
                  style: text.bodyMedium,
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
                Text('Offline command pad',
                    style:
                        text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  'Always works locally, without a microphone or network.',
                  style: text.bodySmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final command in _commands)
                      FilledButton.tonalIcon(
                        onPressed: () => controller.submitVoiceCommand(
                            command.phrase,
                            source: 'manual'),
                        icon: Icon(command.icon, size: 18),
                        label: Text(command.label),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text('Dictate text into the buffer',
                    style: text.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _dictationController,
                        decoration: const InputDecoration(
                          hintText: 'Type words or speak "type ..."',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _submitDictation(controller),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 100,
                      child: FilledButton.icon(
                        onPressed: () => _submitDictation(controller),
                        icon: const Icon(Icons.keyboard_return, size: 18),
                        label: const Text('Type'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Text buffer',
                          style: text.labelLarge
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(
                        controller.draft.isEmpty
                            ? 'Empty — use "type hello" or the Keyboard tab.'
                            : controller.draft,
                        style: text.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${controller.draft.length} characters · saved offline',
                        style: text.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text('Recent commands',
                  style:
                      text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
            TextButton(
              onPressed: controller.events.isEmpty
                  ? null
                  : controller.clearEvents,
              child: const Text('Clear history'),
            ),
          ],
        ),
        Card(
          child: controller.events.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: Text('Commands will appear here.')),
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

class _CommandChip {
  const _CommandChip(this.phrase, this.label, this.icon);
  final String phrase;
  final String label;
  final IconData icon;
}
