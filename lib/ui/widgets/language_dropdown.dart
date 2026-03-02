import 'package:flutter/material.dart';

class LanguageDropdown extends StatelessWidget {
  const LanguageDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;

  static const _langs = ['pt-BR', 'en-US', 'es-ES', 'fr-FR', 'de-DE'];

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      items: _langs.map((lang) => DropdownMenuItem(value: lang, child: Text(lang))).toList(),
      onChanged: (val) => onChanged(val ?? value),
    );
  }
}
