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

  /// Starts a game and skips straight to the vote.
  Future<void> openVote(WidgetTester tester) async {
    container = ProviderContainer(overrides: [
      randomProvider.overrideWithValue(Random(1)),
    ]);
    addTearDown(container.dispose);
    controller().startGame(
      players: players,
      words: const [
        PackEntry(word: 'Stitch', detail: 'from Lilo & Stitch'),
        PackEntry(word: 'Olaf', detail: 'from Frozen'),
      ],
    );
    for (var i = 0; i < players.length; i++) {
      controller().cardSeen();
    }
    controller().startVoting();
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: ImposterGameScreen()),
    ));
  }

  String imposterName() => players[round().imposterIndex];
  String innocentName() => players[(round().imposterIndex + 1) % 3];

  Future<void> voteOut(WidgetTester tester, String name) async {
    await tester.tap(find.widgetWithText(OutlinedButton, name));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes, reveal'));
    await tester.pumpAndSettle();
  }

  testWidgets('Cancel in the confirmation changes nothing', (tester) async {
    await openVote(tester);

    await tester.tap(find.widgetWithText(OutlinedButton, innocentName()));
    await tester.pumpAndSettle();
    expect(find.text('Vote out ${innocentName()}?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(round().phase, ImposterPhase.voting);
  });

  testWidgets('voting out the wrong player: the imposter wins',
      (tester) async {
    await openVote(tester);
    final imposter = imposterName();
    final innocent = innocentName();

    await voteOut(tester, innocent);

    expect(find.text('The imposter wins!'), findsOneWidget);
    expect(
      find.text('You voted out $innocent, but the imposter was $imposter.'),
      findsOneWidget,
    );
    expect(find.text(round().secretWord), findsOneWidget);
    expect(find.text(round().secretDetail!), findsOneWidget);
  });

  testWidgets('catching the imposter, who then guesses wrong', (tester) async {
    await openVote(tester);
    final imposter = imposterName();

    await voteOut(tester, imposter);
    expect(find.text('$imposter was the imposter'), findsOneWidget);

    await tester.tap(find.text('Wrong, we win'));
    await tester.pump();
    expect(find.text('The group wins!'), findsOneWidget);
  });

  testWidgets('catching the imposter, who then guesses right',
      (tester) async {
    await openVote(tester);
    final imposter = imposterName();

    await voteOut(tester, imposter);
    await tester.tap(find.text('They got it, $imposter wins'));
    await tester.pump();

    expect(find.text('The imposter wins!'), findsOneWidget);
    expect(find.text('$imposter was caught, but guessed the word.'),
        findsOneWidget);
  });

  testWidgets("couldn't agree: the imposter gets away", (tester) async {
    await openVote(tester);

    await tester.tap(find.text("We couldn't agree"));
    await tester.pump();

    expect(find.text('The imposter wins!'), findsOneWidget);
    expect(find.text("You couldn't agree, so ${imposterName()} got away."),
        findsOneWidget);
  });

  testWidgets('Play again starts a new round with a new word',
      (tester) async {
    await openVote(tester);
    final firstWord = round().secretWord;

    await tester.tap(find.text("We couldn't agree"));
    await tester.pump();
    await tester.tap(find.text('Play again'));
    await tester.pump();

    expect(round().phase, ImposterPhase.reveal);
    expect(round().secretWord, isNot(firstWord));
    expect(find.text('Pass the phone to'), findsOneWidget);
  });
}
