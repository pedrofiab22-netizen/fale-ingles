import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ui/screens/setup_screen.dart';

void main() {
  runApp(const ProviderScope(child: InterpreteInstantaneoApp()));
}

class InterpreteInstantaneoApp extends StatelessWidget {
  const InterpreteInstantaneoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Interprete Instantâneo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const SetupScreen(),
    );
  }
}
