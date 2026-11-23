import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue_magic/content/content_pack.dart';
import 'package:queue_magic/games/imposter/imposter_controller.dart';
import 'package:queue_magic/games/imposter/imposter_round.dart';

const players = ['Bassma', 'Maya', 'Leo'];
const words = [
  PackEntry(word: 'Space Mountain'),
  PackEntry(word: 'Haunted Mansion'),
  PackEntry(word: 'Jungle Cruise'),
];

void main() {
  late ProviderContainer container;
  ImposterController controller() => container.read(imposterProvider.notifier);
  ImposterRound? round() => container.read(imposterProvider);

  setUp(() {
    container = ProviderContainer(overrides: [
      randomProvider.overrideWithValue(Random(1)),
    ]);
  });
  tearDown(() => container.dispose());

  test('there is no round before a game starts', () {
    expect(round(), isNull);
    expect(() => controller().cardSeen(), throwsStateError);
  });

  test('startGame creates a round with a word from the list', () {
    controller().startGame(players: players, words: words);
    expect(round()!.phase, ImposterPhase.reveal);
    expect(words.map((w) => w.word), contains(round()!.secretWord));
  });

  test('actions update the round', () {
    controller().startGame(players: players, words: words);
    controller().cardSeen();
    expect(round()!.revealIndex, 1);
  });

  test('laps and voting go through the controller', () {
    controller().startGame(players: players, words: words);
    for (var i = 0; i < players.length; i++) {
      controller().cardSeen();
    }
    for (var i = 0; i < players.length; i++) {
      controller().clueGiven();
    }
    expect(round()!.phase, ImposterPhase.lapComplete);
    controller().anotherLap();
    expect(round()!.currentLap, 2);
    controller().startVoting();
    expect(round()!.phase, ImposterPhase.voting);
  });

  test('playAgain keeps the players and picks a different word', () {
    controller().startGame(players: players, words: words);
    final firstWord = round()!.secretWord;
    controller().playAgain();
    expect(round()!.players, players);
    expect(round()!.phase, ImposterPhase.reveal);
    expect(round()!.secretWord, isNot(firstWord));
  });

  test('endGame clears the round', () {
    controller().startGame(players: players, words: words);
    controller().endGame();
    expect(round(), isNull);
  });
}
