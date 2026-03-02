import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/app_models.dart';
import '../../state/conversation_controller.dart';
import '../widgets/conversation_panel.dart';

class ConversationScreen extends ConsumerWidget {
  const ConversationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(conversationProvider);
    final controller = ref.read(conversationProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Conversa ao vivo')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ConversationPanel(title: 'Outra pessoa', data: state.otherPanel, color: Colors.blue),
            const SizedBox(height: 8),
            ConversationPanel(title: 'Eu', data: state.mePanel, color: Colors.green),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: state.micLevel.clamp(0, 1)),
            const SizedBox(height: 6),
            Text('Status: ${state.status.name} ${state.warning.isNotEmpty ? '• ${state.warning}' : ''}'),
            if (state.lastError.isNotEmpty)
              Text(state.lastError, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: state.status == PipelineStatus.listening
                      ? controller.stopListening
                      : controller.startListening,
                  child: Text(state.status == PipelineStatus.listening ? 'Parar' : 'Iniciar'),
                ),
                GestureDetector(
                  onLongPressStart: (_) => controller.startListening(),
                  onLongPressEnd: (_) => controller.stopListening(),
                  child: const Chip(label: Text('Segurar para falar')),
                ),
                OutlinedButton(
                  onPressed: controller.repeatLast10s,
                  child: const Text('Repetir últimos 10s'),
                ),
                OutlinedButton(
                  onPressed: state.config.autoSpeak ? null : controller.speakTranslationNow,
                  child: const Text('Ouvir tradução'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
