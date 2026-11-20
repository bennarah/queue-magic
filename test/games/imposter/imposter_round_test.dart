import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:queue_magic/games/imposter/imposter_round.dart';

const fourPlayers = ['Bassma', 'Maya', 'Leo', 'Sam'];

ImposterRound newRound({
  List<String> players = fourPlayers,
  String word = 'Space Mountain',
  int seed = 1,
  int cluesPerPlayer = 1,
}) =>
    ImposterRound.start(
      players: players,
      secretWord: word,
      random: Random(seed),
      cluesPerPlayer: cluesPerPlayer,
    );

/// Moves a round through the reveal and clue phases to voting.
ImposterRound toVoting(ImposterRound round) {
  var r = round;
  while (r.phase == ImposterPhase.reveal) {
    r = r.cardSeen();
  }
  while (r.phase == ImposterPhase.clues) {
    r = r.clueGiven();
  }
  return r;
}

/// Every player votes using [pick], which gets the voter's index.
ImposterRound voteAll(ImposterRound round, int Function(int voter) pick) {
  var r = round;
  while (r.phase == ImposterPhase.voting) {
    r = r.castVote(pick(r.currentVoter));
  }
  return r;
}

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
      var r = newRound();
      while (r.phase == ImposterPhase.reveal) {
        r = r.cardSeen();
      }
      final order = <int>[];
      while (r.phase == ImposterPhase.clues) {
        order.add(r.currentClueGiver);
        r = r.clueGiven();
      }
      final first = r.firstClueGiver;
      expect(order, [for (var i = 0; i < 4; i++) (first + i) % 4]);
      expect(r.phase, ImposterPhase.voting);
    });

    test('two clues per player means two trips around the group', () {
      final r = newRound(cluesPerPlayer: 2);
      expect(r.totalClues, 8);
      expect(toVoting(r).cluesGiven, 8);
    });
  });

  group('voting', () {
    test('nobody can vote for themselves', () {
      final r = toVoting(newRound());
      expect(() => r.castVote(r.currentVoter), throwsArgumentError);
    });

    test('rejects a vote for a player who does not exist', () {
      final r = toVoting(newRound());
      expect(() => r.castVote(99), throwsRangeError);
    });

    test('catching the imposter gives them a chance to guess', () {
      final r = toVoting(newRound());
      final imp = r.imposterIndex;
      final done = voteAll(
        r,
        (voter) => voter == imp ? (imp + 1) % r.playerCount : imp,
      );
      expect(done.phase, ImposterPhase.imposterGuess);
      expect(done.accusedIndex, imp);
      expect(done.tally[imp], r.playerCount - 1);
    });

    test('voting out the wrong player lets the imposter escape', () {
      final r = toVoting(newRound());
      final imp = r.imposterIndex;
      final innocent = (imp + 1) % r.playerCount;
      final done = voteAll(
        r,
        (voter) => voter == innocent ? imp : innocent,
      );
      expect(done.phase, ImposterPhase.results);
      expect(done.accusedIndex, innocent);
      expect(done.outcome, ImposterOutcome.imposterEscaped);
      expect(done.imposterWon, isTrue);
    });

    test('a tied vote lets the imposter escape', () {
      final r = toVoting(newRound());
      // 0 -> 1, 1 -> 0, 2 -> 3, 3 -> 2: everyone gets one vote.
      final done = voteAll(r, (voter) => voter ^ 1);
      expect(done.phase, ImposterPhase.results);
      expect(done.accusedIndex, isNull);
      expect(done.outcome, ImposterOutcome.imposterEscaped);
    });
  });

  group('imposter guess', () {
    ImposterRound caught({String word = 'Space Mountain'}) {
      final r = toVoting(newRound(word: word));
      final imp = r.imposterIndex;
      return voteAll(
        r,
        (voter) => voter == imp ? (imp + 1) % r.playerCount : imp,
      );
    }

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
    expect(() => r.castVote(1), throwsStateError);
    expect(() => r.submitImposterGuess('x'), throwsStateError);
    expect(() => toVoting(r).cardSeen(), throwsStateError);
  });
}
