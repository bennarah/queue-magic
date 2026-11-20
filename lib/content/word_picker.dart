import 'dart:collection';
import 'dart:math';

import 'content_pack.dart';

/// Picks random words without repeating recent ones, so the same word
/// doesn't come up twice in one afternoon.
class WordPicker {
  WordPicker({
    required List<PackEntry> entries,
    Random? random,
    this.memory = 20,
  })  : _entries = List.unmodifiable(entries),
        _random = random ?? Random();

  final List<PackEntry> _entries;
  final Random _random;

  /// How many recent words to avoid repeating.
  final int memory;

  final Queue<String> _recent = Queue<String>();

  /// Returns a random entry, optionally limited to some difficulties.
  ///
  /// Recently used words are skipped. If every matching word was used
  /// recently, the history is cleared and the full pool is used again.
  PackEntry next({Set<Difficulty>? difficulties}) {
    final pool = difficulties == null
        ? _entries
        : _entries.where((e) => difficulties.contains(e.difficulty)).toList();
    if (pool.isEmpty) {
      throw StateError('No words match the requested difficulties.');
    }

    var fresh = pool.where((e) => !_recent.contains(e.word)).toList();
    if (fresh.isEmpty) {
      _recent.clear();
      fresh = pool.toList();
    }

    final pick = fresh[_random.nextInt(fresh.length)];
    _recent.addLast(pick.word);
    while (_recent.length > memory) {
      _recent.removeFirst();
    }
    return pick;
  }
}
