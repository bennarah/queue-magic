import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../imposter_controller.dart';
import '../imposter_round.dart';

/// One player's turn in the reveal phase.
///
/// 1. Handoff: "Pass the phone to Maya". Maya taps "I'm Maya".
/// 2. Card: Maya presses and holds to see her card. It hides as soon as
///    she lets go. After seeing it at least once she taps Done.
///
/// Give this widget a key per player (the reveal index) so each player
/// starts back at the handoff step.
class RevealView extends ConsumerStatefulWidget {
  const RevealView({super.key, required this.round});

  final ImposterRound round;

  @override
  ConsumerState<RevealView> createState() => _RevealViewState();
}

class _RevealViewState extends ConsumerState<RevealView> {
  /// The right player has confirmed they're holding the phone.
  bool _handedOver = false;

  /// Their finger is on the card right now.
  bool _holding = false;

  /// They've looked at least once, so Done can be pressed.
  bool _hasPeeked = false;

  void _setHolding(bool holding) {
    if (holding == _holding) return;
    if (holding) HapticFeedback.selectionClick();
    setState(() {
      _holding = holding;
      if (holding) _hasPeeked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final round = widget.round;
    final player = round.currentRevealer;
    final name = round.players[player];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: _handedOver
            ? _buildCard(context, round, player, name)
            : _buildHandoff(context, round, player, name),
      ),
    );
  }

  Widget _buildHandoff(
    BuildContext context,
    ImposterRound round,
    int player,
    String name,
  ) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          'Player ${player + 1} of ${round.playerCount}',
          style: theme.textTheme.labelLarge,
        ),
        const Spacer(),
        Text('Pass the phone to', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(
          name,
          style: theme.textTheme.displaySmall,
          textAlign: TextAlign.center,
        ),
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => setState(() => _handedOver = true),
            child: Text("I'm $name"),
          ),
        ),
      ],
    );
  }

  Widget _buildCard(
    BuildContext context,
    ImposterRound round,
    int player,
    String name,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isImposter = round.isImposter(player);
    final isLast = player == round.playerCount - 1;

    final Color cardColor;
    if (!_holding) {
      cardColor = colors.surfaceContainerHighest;
    } else if (isImposter) {
      cardColor = colors.errorContainer;
    } else {
      cardColor = colors.primaryContainer;
    }

    return Column(
      children: [
        Text(
          '$name, press and hold to see your card',
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final area = Offset.zero & constraints.biggest;
              // Listener reports every finger down, move and up. The card
              // shows only while the finger is down AND inside the card,
              // so sliding off hides it right away.
              return Listener(
                key: const Key('holdArea'),
                onPointerDown: (_) => _setHolding(true),
                onPointerMove: (e) => _setHolding(area.contains(e.localPosition)),
                onPointerUp: (_) => _setHolding(false),
                onPointerCancel: (_) => _setHolding(false),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(24),
                  child: _holding
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              round.cardFor(player),
                              key: const Key('cardText'),
                              style: theme.textTheme.headlineMedium,
                              textAlign: TextAlign.center,
                            ),
                            if (round.detailFor(player) case final detail?) ...[
                              const SizedBox(height: 8),
                              Text(
                                detail,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontStyle: FontStyle.italic,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ],
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.touch_app,
                                size: 48, color: colors.outline),
                            const SizedBox(height: 8),
                            Text('Hold here',
                                style: theme.textTheme.titleMedium),
                          ],
                        ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            // Only after they've looked, and not while the card is showing.
            onPressed: _hasPeeked && !_holding
                ? () => ref.read(imposterProvider.notifier).cardSeen()
                : null,
            child: Text(
              isLast ? 'Done, start the clues' : 'Done, pass the phone',
            ),
          ),
        ),
      ],
    );
  }
}
