import 'dart:math';

/// The phases of one imposter round, in order.
///
/// reveal -> clues -> voting -> (imposterGuess) -> results
enum ImposterPhase {
  /// The phone is passed around and each player privately sees their card.
  reveal,

  /// Players take turns giving a one-word clue out loud.
  clues,

  /// The phone is passed around again and each player votes.
  voting,

  /// The imposter was caught and gets one chance to guess the word.
  imposterGuess,

  /// The round is over.
  results,
}

/// How a finished round ended.
enum ImposterOutcome {
  /// The group voted for the wrong person, or the vote was tied.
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
    required this.imposterIndex,
    required this.firstClueGiver,
    required this.cluesPerPlayer,
    required this.phase,
    required this.revealIndex,
    required this.cluesGiven,
    required this.votes,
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
    Random? random,
    int cluesPerPlayer = 1,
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
    if (cluesPerPlayer < 1) {
      throw ArgumentError.value(
          cluesPerPlayer, 'cluesPerPlayer', 'Must be at least 1.');
    }

    final rng = random ?? Random();
    return ImposterRound._(
      players: List.unmodifiable(names),
      secretWord: secretWord.trim(),
      imposterIndex: rng.nextInt(names.length),
      firstClueGiver: rng.nextInt(names.length),
      cluesPerPlayer: cluesPerPlayer,
      phase: ImposterPhase.reveal,
      revealIndex: 0,
      cluesGiven: 0,
      votes: const {},
    );
  }

  static const int minPlayers = 3;
  static const int maxPlayers = 8;

  /// What the imposter sees instead of the secret word.
  static const String imposterCard = "You're the imposter!";

  final List<String> players;
  final String secretWord;
  final int imposterIndex;
  final int firstClueGiver;
  final int cluesPerPlayer;
  final ImposterPhase phase;

  /// During [ImposterPhase.reveal]: whose turn it is to see their card.
  final int revealIndex;

  /// How many clues have been given so far.
  final int cluesGiven;

  /// Voter index -> suspect index.
  final Map<int, int> votes;

  /// The player the group voted out, or null if the vote was tied.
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

  int get totalClues => playerCount * cluesPerPlayer;

  /// Whose turn it is to give a clue. Turns go around the group,
  /// starting from [firstClueGiver].
  int get currentClueGiver {
    _requirePhase(ImposterPhase.clues);
    return (firstClueGiver + cluesGiven) % playerCount;
  }

  /// The current player gave their clue. After the last clue,
  /// the round moves to [ImposterPhase.voting].
  ImposterRound clueGiven() {
    _requirePhase(ImposterPhase.clues);
    final given = cluesGiven + 1;
    if (given == totalClues) {
      return _copyWith(cluesGiven: given, phase: ImposterPhase.voting);
    }
    return _copyWith(cluesGiven: given);
  }

  // ---------------------------------------------------------------- voting

  /// Whose turn it is to vote. Players vote in seat order.
  int get currentVoter {
    _requirePhase(ImposterPhase.voting);
    return votes.length;
  }

  /// The current voter votes for [suspect]. Nobody can vote for themselves.
  /// After the last vote, the result is worked out.
  ImposterRound castVote(int suspect) {
    _requirePhase(ImposterPhase.voting);
    _checkPlayer(suspect);
    final voter = votes.length;
    if (suspect == voter) {
      throw ArgumentError.value(suspect, 'suspect', 'Cannot vote for yourself.');
    }

    final newVotes = Map<int, int>.unmodifiable({...votes, voter: suspect});
    if (newVotes.length < playerCount) {
      return _copyWith(votes: newVotes);
    }
    return _resolveVote(newVotes);
  }

  /// Votes received per player.
  Map<int, int> get tally {
    final counts = <int, int>{};
    for (final suspect in votes.values) {
      counts[suspect] = (counts[suspect] ?? 0) + 1;
    }
    return counts;
  }

  ImposterRound _resolveVote(Map<int, int> allVotes) {
    final counts = <int, int>{};
    for (final suspect in allVotes.values) {
      counts[suspect] = (counts[suspect] ?? 0) + 1;
    }
    final top = counts.values.reduce(max);
    final leaders = counts.entries
        .where((e) => e.value == top)
        .map((e) => e.key)
        .toList();

    // A tie means nobody is voted out, so the imposter escapes.
    if (leaders.length != 1) {
      return _copyWith(
        votes: allVotes,
        phase: ImposterPhase.results,
        outcome: ImposterOutcome.imposterEscaped,
      );
    }

    final accused = leaders.single;
    if (accused == imposterIndex) {
      return _copyWith(
        votes: allVotes,
        accusedIndex: accused,
        phase: ImposterPhase.imposterGuess,
      );
    }
    return _copyWith(
      votes: allVotes,
      accusedIndex: accused,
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
    Map<int, int>? votes,
    int? accusedIndex,
    String? imposterGuess,
    ImposterOutcome? outcome,
  }) =>
      ImposterRound._(
        players: players,
        secretWord: secretWord,
        imposterIndex: imposterIndex,
        firstClueGiver: firstClueGiver,
        cluesPerPlayer: cluesPerPlayer,
        phase: phase ?? this.phase,
        revealIndex: revealIndex ?? this.revealIndex,
        cluesGiven: cluesGiven ?? this.cluesGiven,
        votes: votes ?? this.votes,
        accusedIndex: accusedIndex ?? this.accusedIndex,
        imposterGuess: imposterGuess ?? this.imposterGuess,
        outcome: outcome ?? this.outcome,
      );
}
