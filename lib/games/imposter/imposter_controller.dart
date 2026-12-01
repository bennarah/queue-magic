import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../content/content_pack.dart';
import '../../content/word_picker.dart';
import 'imposter_round.dart';

/// Source of randomness. Tests override this with a seeded Random
/// so rounds come out the same every time.
final randomProvider = Provider<Random>((ref) => Random());

/// Holds the current imposter round and tells the screens when it changes.
///
/// The state is null when no game is in progress.
class ImposterController extends Notifier<ImposterRound?> {
  WordPicker? _picker;

  @override
  ImposterRound? build() => null;

  /// Starts a new game with these players, drawing words from [words].
  void startGame({
    required List<String> players,
    required List<PackEntry> words,
  }) {
    final random = ref.read(randomProvider);
    final picker = WordPicker(entries: words, random: random);
    _picker = picker;
    final entry = picker.next();
    state = ImposterRound.start(
      players: players,
      secretWord: entry.word,
      secretDetail: entry.detail,
      random: random,
    );
  }

  /// Same players, new word, new imposter. Recent words aren't repeated.
  void playAgain() {
    final round = _requireRound();
    final entry = _picker!.next();
    state = ImposterRound.start(
      players: round.players,
      secretWord: entry.word,
      secretDetail: entry.detail,
      random: ref.read(randomProvider),
    );
  }

  void cardSeen() => state = _requireRound().cardSeen();

  void clueGiven() => state = _requireRound().clueGiven();

  void anotherLap() => state = _requireRound().anotherLap();

  void startVoting() => state = _requireRound().startVoting();

  void accuse(int suspect) => state = _requireRound().accuse(suspect);

  void noAgreement() => state = _requireRound().noAgreement();

  void imposterGuessed({required bool correct}) =>
      state = _requireRound().imposterGuessed(correct: correct);

  void submitGuess(String guess) =>
      state = _requireRound().submitImposterGuess(guess);

  /// Leaves the game and goes back to no round.
  void endGame() {
    _picker = null;
    state = null;
  }

  ImposterRound _requireRound() {
    final round = state;
    if (round == null) {
      throw StateError('No game in progress. Call startGame first.');
    }
    return round;
  }
}

final imposterProvider =
    NotifierProvider<ImposterController, ImposterRound?>(ImposterController.new);
