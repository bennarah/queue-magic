import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../imposter_controller.dart';
import '../imposter_round.dart';

/// The imposter was caught. They guess the word out loud, and the group
/// (who all know the word) taps whether they got it.
class GuessView extends ConsumerWidget {
  const GuessView({super.key, required this.round});

  final ImposterRound round;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final controller = ref.read(imposterProvider.notifier);
    final imposter = round.players[round.imposterIndex];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Text(
              'Caught!',
              style: theme.textTheme.labelLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '$imposter was the imposter',
              style: theme.textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              '$imposter gets one guess at the secret word. Say it out loud!',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            Text(
              'Did they get it right?',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: () => controller.imposterGuessed(correct: false),
              child: const Text('Wrong, we win'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => controller.imposterGuessed(correct: true),
              child: Text('They got it, $imposter wins'),
            ),
          ],
        ),
      ),
    );
  }
}
