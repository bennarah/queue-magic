import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'content_pack.dart';

/// The packs bundled with the app, in assets/packs/<id>.json.
const bundledPackIds = ['rides', 'characters', 'movies'];

/// Loads every bundled pack once and keeps them in memory.
final contentPacksProvider = FutureProvider<List<ContentPack>>((ref) {
  return Future.wait(
    bundledPackIds.map((id) async => ContentPack.fromJsonString(
          await rootBundle.loadString('assets/packs/$id.json'),
        )),
  );
});
