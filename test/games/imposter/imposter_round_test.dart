import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:queue_magic/games/imposter/imposter_round.dart';

const fourPlayers = ['Bassma', 'Maya', 'Leo', 'Sam'];

ImposterRound newRound({
  List<String> players = fourPlayers,
  String word = 'Space Mountain',
  int seed = 1,
}) =>
    ImposterRound.start(
      players: players,
      secretWord: word,
      random: Random(seed),
    );

/// Moves a round through the reveal phase to the start of the clues.
ImposterRound toClues(ImposterRound round) {
  var r = round;
  while (r.phase == ImposterPhase.reveal) {
    r = r.cardSeen();
  }
  return r;
}

/// Plays one full lap of clues.
ImposterRound playLap(ImposterRound round) {
  var r = round;
  while (r.phase == ImposterPhase.clues) {
    r = r.clueGiven();
  }
  return r;
}

/// Reveal, one lap of clues, then start voting.
ImposterRound toVoting(ImposterRound round) =>
    playLap(toClues(round)).startVoting();

void main() {
  group('start', () {
    test('rejects fewer than 3 or more than 8 players', () {
      expect(() => newRound(players: ['A', 'B']), throwsArgumentError);
      expect(
        () => newRound(players: List.generate(9, (i) => 'P$i')),
        throwsArgumentError,
      );
    });

    test('rejects empty or duplicate names', () {
      expect(() => newRound(players: ['A', ' ', 'C']), throwsArgumentError);
      expect(() => newRound(players: ['A', 'a', 'C']), throwsArgumentError);
    });

    test('rejects an empty secret word', () {
      expect(() => newRound(word: '  '), throwsArgumentError);
    });

    test('the same seed gives the same round', () {
      final a = newRound(seed: 42);
      final b = newRound(seed: 42);
      expect(a.imposterIndex, b.imposterIndex);
      expect(a.firstClueGiver, b.firstClueGiver);
    });

    test('starts in the reveal phase with the first player', () {
      final r = newRound();
      expect(r.phase, ImposterPhase.reveal);
      expect(r.currentRevealer, 0);
    });
  });

  group('reveal', () {
    test('exactly one player gets the imposter card', () {
      final r = newRound();
      final cards = List.generate(r.playerCount, r.cardFor);
      expect(cards.where((c) => c == ImposterRound.imposterCard).length, 1);
      expect(cards.where((c) => c == 'Space Mountain').length, 3);
      expect(r.cardFor(r.imposterIndex), ImposterRound.imposterCard);
    });

    test('the detail line is shown to everyone except the imposter', () {
      final r = ImposterRound.start(
        players: fourPlayers,
        secretWord: 'Stitch',
        secretDetail: 'from Lilo & Stitch',
        random: Random(1),
      );
      for (var i = 0; i < r.playerCount; i++) {
        expect(
          r.detailFor(i),
          r.isImposter(i) ? isNull : 'from Lilo & Stitch',
        );
      }
    });

    test('passes the phone around, then moves to clues', () {
      var r = newRound();
      for (var i = 0; i < fourPlayers.length; i++) {
        expect(r.currentRevealer, i);
        r = r.cardSeen();
      }
      expect(r.phase, ImposterPhase.clues);
    });
  });

  group('clues', () {
    test('turns start at the first clue giver and wrap around', () {
      var r = toClues(newRound());
      final order = <int>[];
      while (r.phase == ImposterPhase.clues) {
        order.add(r.currentClueGiver);
        r = r.clueGiven();
      }
      final first = r.firstClueGiver;
      expect(order, [for (var i = 0; i < 4; i++) (first + i) % 4]);
      expect(r.phase, ImposterPhase.lapComplete);
      expect(r.lapsCompleted, 1);
    });

    test('another lap goes around in the same order', () {
      final afterOne = playLap(toClues(newRound()));
      final second = afterOne.anotherLap();
      expect(second.phase, ImposterPhase.clues);
      expect(second.currentLap, 2);
      expect(second.currentClueGiver, second.firstClueGiver);
      expect(playLap(second).lapsCompleted, 2);
    });

    test('laps keep going until the group starts voting', () {
      var r = toClues(newRound());
      for (var lap = 0; lap < 5; lap++) {
        r = playLap(r);
        expect(r.phase, ImposterPhase.lapComplete);
        if (lap < 4) r = r.anotherLap();
      }
      expect(r.lapsCompleted, 5);
      expect(r.startVoting().phase, ImposterPhase.voting);
    });

    test('voting can start in the middle of a lap', () {
      final r = toClues(newRound()).clueGiven();
      expect(r.startVoting().phase, ImposterPhase.voting);
    });

    test('voting cannot start before the clues', () {
      expect(() => newRound().startVoting(), throwsStateError);
    });
  });

  group('voting', () {
    test('accusing the imposter gives them a chance to guess', () {
      final r = toVoting(newRound());
      final done = r.accuse(r.imposterIndex);
      expect(done.phase, ImposterPhase.imposterGuess);
      expect(done.accusedIndex, r.imposterIndex);
    });

    test('accusing the wrong player lets the imposter escape', () {
      final r = toVoting(newRound());
      final innocent = (r.imposterIndex + 1) % r.playerCount;
      final done = r.accuse(innocent);
      expect(done.phase, ImposterPhase.results);
      expect(done.accusedIndex, innocent);
      expect(done.outcome, ImposterOutcome.imposterEscaped);
      expect(done.imposterWon, isTrue);
    });

    test('not agreeing lets the imposter escape', () {
      final done = toVoting(newRound()).noAgreement();
      expect(done.phase, ImposterPhase.results);
      expect(done.accusedIndex, isNull);
      expect(done.outcome, ImposterOutcome.imposterEscaped);
    });

    test('rejects a player who does not exist', () {
      final r = toVoting(newRound());
      expect(() => r.accuse(99), throwsRangeError);
    });
  });

  group('imposter guess', () {
    ImposterRound caught({String word = 'Space Mountain'}) {
      final r = toVoting(newRound(word: word));
      return r.accuse(r.imposterIndex);
    }

    test('the group judges an out-loud guess', () {
      expect(caught().imposterGuessed(correct: true).outcome,
          ImposterOutcome.imposterGuessedWord);
      expect(caught().imposterGuessed(correct: false).outcome,
          ImposterOutcome.groupWon);
    });

    test('a wrong guess means the group wins', () {
      final done = caught().submitImposterGuess('Haunted Mansion');
      expect(done.phase, ImposterPhase.results);
      expect(done.outcome, ImposterOutcome.groupWon);
      expect(done.imposterWon, isFalse);
    });

    test('a right guess means the imposter wins', () {
      final done = caught().submitImposterGuess('space mountain');
      expect(done.outcome, ImposterOutcome.imposterGuessedWord);
      expect(done.imposterWon, isTrue);
    });

    test('capitals, punctuation and a leading "the" are ignored', () {
      final done =
          caught(word: 'The Lion King').submitImposterGuess('lion king!');
      expect(done.outcome, ImposterOutcome.imposterGuessedWord);
    });
  });

  test('actions in the wrong phase throw', () {
    final r = newRound();
    expect(r.clueGiven, throwsStateError);
    expect(() => r.accuse(1), throwsStateError);
    expect(() => r.submitImposterGuess('x'), throwsStateError);
    expect(() => toVoting(r).cardSeen(), throwsStateError);
  });
}
