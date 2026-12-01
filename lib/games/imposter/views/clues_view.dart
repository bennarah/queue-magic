import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../imposter_controller.dart';
import '../imposter_round.dart';

/// The clue laps: shows the whole speaking order with the current player
/// highlighted. Also handles the end of a lap (another lap or vote).
class CluesView extends ConsumerWidget {
  const CluesView({super.key, required this.round});

  final ImposterRound round;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final controller = ref.read(imposterProvider.notifier);
    final n = round.playerCount;
    final lapDone = round.phase == ImposterPhase.lapComplete;

    // Speaking order for every lap, starting with the first clue giver.
    final order = [for (var i = 0; i < n; i++) (round.firstClueGiver + i) % n];
    // How far into the current lap we are (n when the lap is done).
    final position = lapDone ? n : round.cluesGiven % n;
    final lap = lapDone ? round.lapsCompleted : round.currentLap;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Lap $lap',
              style: theme.textTheme.labelLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              lapDone ? 'Lap $lap done!' : "${round.players[order[position]]}'s turn",
              style: theme.textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              lapDone
                  ? 'Does everyone know who the imposter is?'
                  : 'Say one word about the secret word. Not too obvious!',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  for (var i = 0; i < n; i++)
                    _OrderTile(
                      name: round.players[order[i]],
                      number: i + 1,
                      status: i < position
                          ? _TurnStatus.done
                          : i == position
                              ? _TurnStatus.current
                              : _TurnStatus.upcoming,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (lapDone) ...[
              FilledButton(
                onPressed: controller.anotherLap,
                child: const Text('Another lap'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: controller.startVoting,
                child: const Text('Ready to vote'),
              ),
            ] else ...[
              FilledButton(
                onPressed: controller.clueGiven,
                child: Text(
                  position == n - 1
                      ? 'Finish lap'
                      : 'Next: ${round.players[order[position + 1]]}',
                ),
              ),
              const SizedBox(height: 8),
              // Voting is allowed mid-lap if someone gives themselves away.
              TextButton(
                onPressed: controller.startVoting,
                child: const Text('We know who it is, vote now'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum _TurnStatus { done, current, upcoming }

class _OrderTile extends StatelessWidget {
  const _OrderTile({
    required this.name,
    required this.number,
    required this.status,
  });

  final String name;
  final int number;
  final _TurnStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isCurrent = status == _TurnStatus.current;

    final Widget leading = switch (status) {
      _TurnStatus.done => Icon(Icons.check_circle, color: colors.primary),
      _TurnStatus.current =>
        Icon(Icons.record_voice_over, color: colors.onPrimaryContainer),
      _TurnStatus.upcoming => CircleAvatar(
          radius: 12,
          backgroundColor: colors.surfaceContainerHighest,
          child: Text('$number', style: const TextStyle(fontSize: 12)),
        ),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: ListTile(
        leading: leading,
        title: Text(
          name,
          style: TextStyle(
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
            color: status == _TurnStatus.done ? colors.outline : null,
          ),
        ),
        tileColor: isCurrent ? colors.primaryContainer : null,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
