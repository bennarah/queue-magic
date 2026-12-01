import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue_magic/content/content_pack.dart';
import 'package:queue_magic/games/imposter/imposter_controller.dart';
import 'package:queue_magic/games/imposter/imposter_game_screen.dart';
import 'package:queue_magic/games/imposter/imposter_round.dart';

const players = ['Bassma', 'Maya', 'Leo'];

void main() {
  late ProviderContainer container;
  ImposterRound round() => container.read(imposterProvider)!;
  ImposterController controller() => container.read(imposterProvider.notifier);

  /// Starts a game and skips straight to the clues.
  Future<void> openClues(WidgetTester tester) async {
    container = ProviderContainer(overrides: [
      randomProvider.overrideWithValue(Random(1)),
    ]);
    addTearDown(container.dispose);
    controller().startGame(
      players: players,
      words: const [PackEntry(word: 'Space Mountain')],
    );
    for (var i = 0; i < players.length; i++) {
      controller().cardSeen();
    }
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: ImposterGameScreen()),
    ));
  }

  String nameAt(int positionInLap) =>
      players[(round().firstClueGiver + positionInLap) % players.length];

  testWidgets('shows the whole order and whose turn it is', (tester) async {
    await openClues(tester);

    expect(find.text('Lap 1'), findsOneWidget);
    expect(find.text("${nameAt(0)}'s turn"), findsOneWidget);
    for (final name in players) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.text('Next: ${nameAt(1)}'), findsOneWidget);
  });

  testWidgets('Next moves to the next player', (tester) async {
    await openClues(tester);

    await tester.tap(find.text('Next: ${nameAt(1)}'));
    await tester.pump();

    expect(find.text("${nameAt(1)}'s turn"), findsOneWidget);
    expect(find.text('Next: ${nameAt(2)}'), findsOneWidget);
  });

  testWidgets('after a lap: another lap or vote', (tester) async {
    await openClues(tester);

    await tester.tap(find.text('Next: ${nameAt(1)}'));
    await tester.pump();
    await tester.tap(find.text('Next: ${nameAt(2)}'));
    await tester.pump();
    await tester.tap(find.text('Finish lap'));
    await tester.pump();

    expect(find.text('Lap 1 done!'), findsOneWidget);
    await tester.tap(find.text('Another lap'));
    await tester.pump();
    expect(find.text('Lap 2'), findsOneWidget);
    expect(find.text("${nameAt(0)}'s turn"), findsOneWidget);
  });

  testWidgets('the group can vote in the middle of a lap', (tester) async {
    await openClues(tester);

    await tester.tap(find.text('We know who it is, vote now'));
    await tester.pump();

    expect(round().phase, ImposterPhase.voting);
  });
}
