import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../imposter_controller.dart';
import '../imposter_round.dart';

/// Who won, why, and what the word was. Then play again.
class ResultsView extends ConsumerWidget {
  const ResultsView({super.key, required this.round});

  final ImposterRound round;

  String _reason() {
    final imposter = round.players[round.imposterIndex];
    switch (round.outcome!) {
      case ImposterOutcome.imposterEscaped:
        final accused = round.accusedIndex;
        return accused == null
            ? "You couldn't agree, so $imposter got away."
            : 'You voted out ${round.players[accused]}, '
                'but the imposter was $imposter.';
      case ImposterOutcome.imposterGuessedWord:
        return '$imposter was caught, but guessed the word.';
      case ImposterOutcome.groupWon:
        return "$imposter was caught and couldn't guess the word.";
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final controller = ref.read(imposterProvider.notifier);
    final imposterWon = round.imposterWon;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Text(
              imposterWon ? 'The imposter wins!' : 'The group wins!',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: imposterWon ? colors.error : colors.primary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              _reason(),
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text('The word was', style: theme.textTheme.labelLarge),
                    const SizedBox(height: 4),
                    Text(
                      round.secretWord,
                      style: theme.textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    if (round.secretDetail case final detail?)
                      Text(
                        detail,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            FilledButton(
              onPressed: controller.playAgain,
              child: const Text('Play again'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () {
                Navigator.of(context).pop();
                controller.endGame();
              },
              child: const Text('Change players'),
            ),
          ],
        ),
      ),
    );
  }
}
