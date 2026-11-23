import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'imposter_controller.dart';

/// Shows the screen for whichever phase the round is in.
///
/// Placeholder for now: each phase gets its own screen in the next steps.
class ImposterGameScreen extends ConsumerWidget {
  const ImposterGameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final round = ref.watch(imposterProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Imposter')),
      body: Center(
        child: round == null
            ? const Text('No game in progress.')
            : Text(
                'Phase: ${round.phase.name}\n'
                'Players: ${round.players.join(', ')}',
                textAlign: TextAlign.center,
              ),
      ),
    );
  }
}
