import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'games/imposter/imposter_setup_screen.dart';

void main() {
  runApp(const ProviderScope(child: QueueMagicApp()));
}

class QueueMagicApp extends StatelessWidget {
  const QueueMagicApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Queue Magic',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      // The game hub comes later. For now the app opens on the imposter game.
      home: const ImposterSetupScreen(),
    );
  }
}
