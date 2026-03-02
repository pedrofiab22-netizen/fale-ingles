import 'package:flutter/material.dart';

import '../../models/app_models.dart';

class ConversationPanel extends StatelessWidget {
  const ConversationPanel({super.key, required this.title, required this.data, required this.color});

  final String title;
  final ConversationPanelData data;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        color: color.withOpacity(0.08),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Text('Original: ${data.partialOriginal.isNotEmpty ? data.partialOriginal : data.finalOriginal}'),
              const SizedBox(height: 8),
              Text('Tradução: ${data.partialTranslation.isNotEmpty ? data.partialTranslation : data.finalTranslation}'),
            ],
          ),
        ),
      ),
    );
  }
}
