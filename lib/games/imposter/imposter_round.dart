import 'dart:math';

/// The phases of one imposter round, in order.
///
/// reveal -> clues -> lapComplete -> (more laps...) -> voting
///   -> (imposterGuess) -> results
enum ImposterPhase {
  /// The phone is passed around and each player privately sees their card.
  reveal,

  /// Players take turns giving a one-word clue out loud.
  clues,

  /// Everyone has given a clue this lap. The group picks another lap
  /// or starts the vote.
  lapComplete,

  /// The group points, argues and agrees out loud on who the imposter
  /// is, then taps that player.
  voting,

  /// The imposter was caught and gets one chance to guess the word.
  imposterGuess,

  /// The round is over.
  results,
}

/// How a finished round ended.
enum ImposterOutcome {
  /// The group accused the wrong person, or couldn't agree.
  imposterEscaped,

  /// The imposter was caught but guessed the secret word.
  imposterGuessedWord,

  /// The imposter was caught and guessed wrong.
  groupWon,
}

/// One round of the imposter game.
///
/// The state is immutable: every action returns a new [ImposterRound].
/// Calling an action in the wrong phase throws a [StateError].
/// Players are referred to by their index in [players].
class ImposterRound {
  const ImposterRound._({
    required this.players,
    required this.secretWord,
    this.secretDetail,
    required this.imposterIndex,
    required this.firstClueGiver,
    required this.phase,
    required this.revealIndex,
    required this.cluesGiven,
    this.accusedIndex,
    this.imposterGuess,
    this.outcome,
  });

  /// Starts a new round. The imposter and the first clue giver are random.
  ///
  /// Pass a seeded [random] in tests to get the same round every time.
  factory ImposterRound.start({
    required List<String> players,
    required String secretWord,
    String? secretDetail,
    Random? random,
  }) {
    final names = players.map((p) => p.trim()).toList();
    if (names.length < minPlayers || names.length > maxPlayers) {
      throw ArgumentError.value(names.length, 'players',
          'Needs $minPlayers to $maxPlayers players.');
    }
    if (names.any((n) => n.isEmpty)) {
      throw ArgumentError.value(players, 'players', 'Names cannot be empty.');
    }
    if (names.map((n) => n.toLowerCase()).toSet().length != names.length) {
      throw ArgumentError.value(players, 'players', 'Names must be unique.');
    }
    if (secretWord.trim().isEmpty) {
      throw ArgumentError.value(
          secretWord, 'secretWord', 'Secret word cannot be empty.');
    }

    final rng = random ?? Random();
    return ImposterRound._(
      players: List.unmodifiable(names),
      secretWord: secretWord.trim(),
      secretDetail: secretDetail,
      imposterIndex: rng.nextInt(names.length),
      firstClueGiver: rng.nextInt(names.length),
      phase: ImposterPhase.reveal,
      revealIndex: 0,
      cluesGiven: 0,
    );
  }

  static const int minPlayers = 3;
  static const int maxPlayers = 8;

  /// What the imposter sees instead of the secret word.
  static const String imposterCard = "You're the imposter!";

  final List<String> players;
  final String secretWord;

  /// Extra line shown under the word on real cards, e.g. the movie a
  /// character is from. Never shown to the imposter.
  final String? secretDetail;
  final int imposterIndex;
  final int firstClueGiver;
  final ImposterPhase phase;

  /// During [ImposterPhase.reveal]: whose turn it is to see their card.
  final int revealIndex;

  /// How many clues have been given so far, across all laps.
  final int cluesGiven;

  /// The player the group accused, or null if they couldn't agree.
  final int? accusedIndex;

  /// The caught imposter's guess, if they made one.
  final String? imposterGuess;

  /// Set once [phase] is [ImposterPhase.results].
  final ImposterOutcome? outcome;

  int get playerCount => players.length;

  bool isImposter(int player) => player == imposterIndex;

  /// The text shown on [player]'s card during the reveal.
  String cardFor(int player) {
    _checkPlayer(player);
    return isImposter(player) ? imposterCard : secretWord;
  }

  /// The extra line under [player]'s card, or null (always null for the
  /// imposter, since it would be a hint).
  String? detailFor(int player) {
    _checkPlayer(player);
    return isImposter(player) ? null : secretDetail;
  }

  // ---------------------------------------------------------------- reveal

  /// The player who should be holding the phone right now.
  int get currentRevealer {
    _requirePhase(ImposterPhase.reveal);
    return revealIndex;
  }

  /// The current player has seen their card and passes the phone on.
  /// After the last player, the round moves to [ImposterPhase.clues].
  ImposterRound cardSeen() {
    _requirePhase(ImposterPhase.reveal);
    final next = revealIndex + 1;
    if (next == playerCount) {
      return _copyWith(phase: ImposterPhase.clues);
    }
    return _copyWith(revealIndex: next);
  }

  // ----------------------------------------------------------------- clues

  /// Laps where every player has given a clue.
  int get lapsCompleted => cluesGiven ~/ playerCount;

  /// The lap being played now, starting at 1.
  int get currentLap => lapsCompleted + 1;

  /// Whose turn it is to give a clue. Every lap goes around the group
  /// in the same order, starting from [firstClueGiver].
  int get currentClueGiver {
    _requirePhase(ImposterPhase.clues);
    return (firstClueGiver + cluesGiven) % playerCount;
  }

  /// The current player gave their clue. After the last player in the
  /// lap, the round moves to [ImposterPhase.lapComplete].
  ImposterRound clueGiven() {
    _requirePhase(ImposterPhase.clues);
    final given = cluesGiven + 1;
    if (given % playerCount == 0) {
      return _copyWith(cluesGiven: given, phase: ImposterPhase.lapComplete);
    }
    return _copyWith(cluesGiven: given);
  }

  /// The group wants more clues: start another lap.
  ImposterRound anotherLap() {
    _requirePhase(ImposterPhase.lapComplete);
    return _copyWith(phase: ImposterPhase.clues);
  }

  /// The group is ready to vote. Allowed after a lap, or in the middle
  /// of one if everyone already knows.
  ImposterRound startVoting() {
    if (phase != ImposterPhase.lapComplete && phase != ImposterPhase.clues) {
      throw StateError('Voting can only start during or after clues, '
          'but the round is in $phase.');
    }
    return _copyWith(phase: ImposterPhase.voting);
  }

  // ---------------------------------------------------------------- voting

  /// The group agreed out loud on [suspect]. If that's the imposter,
  /// they get one chance to guess the word. Otherwise the imposter escapes.
  ImposterRound accuse(int suspect) {
    _requirePhase(ImposterPhase.voting);
    _checkPlayer(suspect);
    if (suspect == imposterIndex) {
      return _copyWith(
        accusedIndex: suspect,
        phase: ImposterPhase.imposterGuess,
      );
    }
    return _copyWith(
      accusedIndex: suspect,
      phase: ImposterPhase.results,
      outcome: ImposterOutcome.imposterEscaped,
    );
  }

  /// The group couldn't agree on anyone, so the imposter escapes.
  ImposterRound noAgreement() {
    _requirePhase(ImposterPhase.voting);
    return _copyWith(
      phase: ImposterPhase.results,
      outcome: ImposterOutcome.imposterEscaped,
    );
  }

  // --------------------------------------------------------- imposter guess

  /// The caught imposter's one guess at the secret word. Capitals,
  /// punctuation and a leading "the" don't matter.
  ImposterRound submitImposterGuess(String guess) {
    _requirePhase(ImposterPhase.imposterGuess);
    final correct = _normalize(guess) == _normalize(secretWord);
    return _copyWith(
      imposterGuess: guess,
      phase: ImposterPhase.results,
      outcome: correct
          ? ImposterOutcome.imposterGuessedWord
          : ImposterOutcome.groupWon,
    );
  }

  /// The caught imposter guessed out loud and the group judged it.
  ImposterRound imposterGuessed({required bool correct}) {
    _requirePhase(ImposterPhase.imposterGuess);
    return _copyWith(
      phase: ImposterPhase.results,
      outcome: correct
          ? ImposterOutcome.imposterGuessedWord
          : ImposterOutcome.groupWon,
    );
  }

  /// True once the round is over and the imposter won.
  bool get imposterWon =>
      outcome != null && outcome != ImposterOutcome.groupWon;

  // --------------------------------------------------------------- helpers

  static String _normalize(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9 ]'), '')
      .trim()
      .replaceFirst(RegExp(r'^the '), '')
      .replaceAll(' ', '');

  void _requirePhase(ImposterPhase expected) {
    if (phase != expected) {
      throw StateError('Expected phase $expected but the round is in $phase.');
    }
  }

  void _checkPlayer(int player) {
    if (player < 0 || player >= playerCount) {
      throw RangeError.range(player, 0, playerCount - 1, 'player');
    }
  }

  ImposterRound _copyWith({
    ImposterPhase? phase,
    int? revealIndex,
    int? cluesGiven,
    int? accusedIndex,
    String? imposterGuess,
    ImposterOutcome? outcome,
  }) =>
      ImposterRound._(
        players: players,
        secretWord: secretWord,
        secretDetail: secretDetail,
        imposterIndex: imposterIndex,
        firstClueGiver: firstClueGiver,
        phase: phase ?? this.phase,
        revealIndex: revealIndex ?? this.revealIndex,
        cluesGiven: cluesGiven ?? this.cluesGiven,
        accusedIndex: accusedIndex ?? this.accusedIndex,
        imposterGuess: imposterGuess ?? this.imposterGuess,
        outcome: outcome ?? this.outcome,
      );
}
