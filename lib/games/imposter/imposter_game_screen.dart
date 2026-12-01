import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'imposter_controller.dart';
import 'imposter_round.dart';
import 'views/clues_view.dart';
import 'views/guess_view.dart';
import 'views/results_view.dart';
import 'views/reveal_view.dart';
import 'views/vote_view.dart';

/// Shows the view for whichever phase the round is in.
class ImposterGameScreen extends ConsumerWidget {
  const ImposterGameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final round = ref.watch(imposterProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Imposter')),
      body: round == null
          ? const Center(child: Text('No game in progress.'))
          : _viewFor(round),
    );
  }

  Widget _viewFor(ImposterRound round) {
    switch (round.phase) {
      case ImposterPhase.reveal:
        // A new key per player resets the view to the handoff step.
        return RevealView(key: ValueKey(round.revealIndex), round: round);
      case ImposterPhase.clues:
      case ImposterPhase.lapComplete:
        return CluesView(round: round);
      case ImposterPhase.voting:
        return VoteView(round: round);
      case ImposterPhase.imposterGuess:
        return GuessView(round: round);
      case ImposterPhase.results:
        return ResultsView(round: round);
    }
  }
}
