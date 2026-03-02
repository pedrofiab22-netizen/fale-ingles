import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/app_models.dart';
import '../../state/conversation_controller.dart';
import '../widgets/language_dropdown.dart';
import 'conversation_screen.dart';

class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});

  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  late SetupConfig _config;

  @override
  void initState() {
    super.initState();
    _config = ref.read(conversationProvider).config;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Interprete Instantâneo')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            LanguageDropdown(
              label: 'Idioma Eu',
              value: _config.myLang,
              onChanged: (v) => setState(() => _config = _config.copyWith(myLang: v)),
            ),
            const SizedBox(height: 16),
            LanguageDropdown(
              label: 'Idioma Outra pessoa',
              value: _config.otherLang,
              onChanged: (v) => setState(() => _config = _config.copyWith(otherLang: v)),
            ),
            SwitchListTile.adaptive(
              title: const Text('Falar tradução automaticamente'),
              value: _config.autoSpeak,
              onChanged: (v) => setState(() => _config = _config.copyWith(autoSpeak: v)),
            ),
            SwitchListTile.adaptive(
              title: const Text('Modo barulhento'),
              value: _config.noisyMode,
              onChanged: (v) => setState(() => _config = _config.copyWith(noisyMode: v)),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                onPressed: () {
                  ref.read(conversationProvider.notifier).updateConfig(_config);
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ConversationScreen()));
                },
                child: const Text('Começar', style: TextStyle(fontSize: 20)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
