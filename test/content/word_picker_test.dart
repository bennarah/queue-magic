import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:queue_magic/content/content_pack.dart';
import 'package:queue_magic/content/word_picker.dart';

const entries = [
  PackEntry(word: 'Space Mountain', difficulty: Difficulty.easy),
  PackEntry(word: 'Haunted Mansion', difficulty: Difficulty.easy),
  PackEntry(word: 'Matterhorn Bobsleds', difficulty: Difficulty.medium),
  PackEntry(word: 'Autopia', difficulty: Difficulty.hard),
];

void main() {
  test('no repeats until every word has been used', () {
    final picker = WordPicker(entries: entries, random: Random(7));
    final words = {for (var i = 0; i < 4; i++) picker.next().word};
    expect(words.length, 4);
  });

  test('starts over once every word has been used', () {
    final picker = WordPicker(entries: entries, random: Random(7));
    for (var i = 0; i < 4; i++) {
      picker.next();
    }
    expect(() => picker.next(), returnsNormally);
  });

  test('can limit words to some difficulties', () {
    final picker = WordPicker(entries: entries, random: Random(3));
    for (var i = 0; i < 10; i++) {
      expect(picker.next(difficulties: {Difficulty.easy}).difficulty,
          Difficulty.easy);
    }
  });

  test('throws when no word matches', () {
    final picker = WordPicker(entries: const [
      PackEntry(word: 'Autopia', difficulty: Difficulty.hard),
    ]);
    expect(() => picker.next(difficulties: {Difficulty.easy}),
        throwsStateError);
  });

  test('parses a pack from JSON, with medium as the default difficulty', () {
    final pack = ContentPack.fromJsonString('''
      {"id": "rides", "name": "Rides", "entries": [
        {"word": "Space Mountain", "difficulty": "easy"},
        {"word": "Autopia", "detail": "in Tomorrowland"}
      ]}
    ''');
    expect(pack.name, 'Rides');
    expect(pack.entries.first.difficulty, Difficulty.easy);
    expect(pack.entries.last.difficulty, Difficulty.medium);
    expect(pack.entries.first.detail, isNull);
    expect(pack.entries.last.detail, 'in Tomorrowland');
  });
}
