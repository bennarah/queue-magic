import 'dart:convert';

/// How hard a word is to guess or describe.
enum Difficulty { easy, medium, hard }

/// One word or name in a content pack, e.g. "Space Mountain".
class PackEntry {
  const PackEntry({required this.word, this.difficulty = Difficulty.medium});

  factory PackEntry.fromJson(Map<String, dynamic> json) => PackEntry(
        word: json['word'] as String,
        difficulty: Difficulty.values
            .byName(json['difficulty'] as String? ?? Difficulty.medium.name),
      );

  final String word;
  final Difficulty difficulty;
}

/// A themed list of words that any game can draw from
/// (rides, characters, movies, ...).
class ContentPack {
  const ContentPack({
    required this.id,
    required this.name,
    required this.entries,
  });

  factory ContentPack.fromJson(Map<String, dynamic> json) => ContentPack(
        id: json['id'] as String,
        name: json['name'] as String,
        entries: (json['entries'] as List)
            .map((e) => PackEntry.fromJson(e as Map<String, dynamic>))
            .toList(growable: false),
      );

  factory ContentPack.fromJsonString(String source) =>
      ContentPack.fromJson(jsonDecode(source) as Map<String, dynamic>);

  final String id;
  final String name;
  final List<PackEntry> entries;
}
