import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../imposter_controller.dart';
import '../imposter_round.dart';

/// The group argues out loud, then taps who they voted out.
/// A confirmation stops a wrong tap from spoiling the result.
class VoteView extends ConsumerWidget {
  const VoteView({super.key, required this.round});

  final ImposterRound round;

  Future<void> _confirm(BuildContext context, WidgetRef ref, int player) async {
    final name = round.players[player];
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Vote out $name?'),
        content: const Text('This reveals whether they were the imposter.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Yes, reveal'),
          ),
        ],
      ),
    );
    if (sure == true) {
      ref.read(imposterProvider.notifier).accuse(player);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Who did you vote out?',
              style: theme.textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              'Argue it out, then tap the player the group picked.',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: [
                  for (var i = 0; i < round.playerCount; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        onPressed: () => _confirm(context, ref, i),
                        child: Text(round.players[i]),
                      ),
                    ),
                ],
              ),
            ),
            TextButton(
              onPressed: ref.read(imposterProvider.notifier).noAgreement,
              child: const Text("We couldn't agree"),
            ),
          ],
        ),
      ),
    );
  }
}
