import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saves the last group's player names on the phone, so a group playing
/// several games in one park day doesn't retype them.
class PlayerNamesStore {
  static const _key = 'imposter.playerNames';

  Future<List<String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? const [];
  }

  Future<void> save(List<String> names) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, names);
  }
}

final playerNamesStoreProvider = Provider((ref) => PlayerNamesStore());
