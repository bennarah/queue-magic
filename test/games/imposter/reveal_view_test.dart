import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue_magic/content/content_pack.dart';
import 'package:queue_magic/games/imposter/imposter_controller.dart';
import 'package:queue_magic/games/imposter/imposter_game_screen.dart';
import 'package:queue_magic/games/imposter/imposter_round.dart';

void main() {
  late ProviderContainer container;

  Future<void> openGame(WidgetTester tester) async {
    container = ProviderContainer(overrides: [
      randomProvider.overrideWithValue(Random(1)),
    ]);
    addTearDown(container.dispose);
    container.read(imposterProvider.notifier).startGame(
      players: ['Bassma', 'Maya', 'Leo'],
      words: const [PackEntry(word: 'Space Mountain')],
    );
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(home: ImposterGameScreen()),
    ));
  }

  ImposterRound round() => container.read(imposterProvider)!;
  FilledButton button(WidgetTester tester, String label) =>
      tester.widget<FilledButton>(find.widgetWithText(FilledButton, label));

  testWidgets('the card only shows while it is held', (tester) async {
    await openGame(tester);
    final card = round().cardFor(0);

    expect(find.text('Bassma'), findsOneWidget);
    await tester.tap(find.text("I'm Bassma"));
    await tester.pump();

    expect(find.text(card), findsNothing);
    expect(button(tester, 'Done, pass the phone').onPressed, isNull);

    final finger = await tester
        .startGesture(tester.getCenter(find.byKey(const Key('holdArea'))));
    await tester.pump();
    expect(find.text(card), findsOneWidget);
    // Done stays off while the card is showing.
    expect(button(tester, 'Done, pass the phone').onPressed, isNull);

    await finger.up();
    await tester.pump();
    expect(find.text(card), findsNothing);
    expect(button(tester, 'Done, pass the phone').onPressed, isNotNull);
  });

  testWidgets('sliding off the card hides it', (tester) async {
    await openGame(tester);
    final card = round().cardFor(0);
    await tester.tap(find.text("I'm Bassma"));
    await tester.pump();

    final area = find.byKey(const Key('holdArea'));
    final finger = await tester.startGesture(tester.getCenter(area));
    await tester.pump();
    expect(find.text(card), findsOneWidget);

    // Slide just above the card, finger still down.
    await finger.moveTo(tester.getTopLeft(area) - const Offset(0, 10));
    await tester.pump();
    expect(find.text(card), findsNothing);

    // Slide back onto the card: it shows again.
    await finger.moveTo(tester.getCenter(area));
    await tester.pump();
    expect(find.text(card), findsOneWidget);

    await finger.up();
  });

  testWidgets('Done passes the phone to the next player', (tester) async {
    await openGame(tester);

    await tester.tap(find.text("I'm Bassma"));
    await tester.pump();
    final finger = await tester
        .startGesture(tester.getCenter(find.byKey(const Key('holdArea'))));
    await finger.up();
    await tester.pump();
    await tester.tap(find.text('Done, pass the phone'));
    await tester.pump();

    expect(round().revealIndex, 1);
    expect(find.text('Maya'), findsOneWidget);
    expect(find.text("I'm Maya"), findsOneWidget);
  });

  testWidgets('after the last player, the clues begin', (tester) async {
    await openGame(tester);

    for (final name in ['Bassma', 'Maya', 'Leo']) {
      await tester.tap(find.text("I'm $name"));
      await tester.pump();
      final finger = await tester
          .startGesture(tester.getCenter(find.byKey(const Key('holdArea'))));
      await finger.up();
      await tester.pump();
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
    }

    expect(round().phase, ImposterPhase.clues);
  });
}
