import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue_magic/content/content_packs_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every bundled pack loads and has words', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final packs = await container.read(contentPacksProvider.future);
    expect(packs.map((p) => p.id), bundledPackIds);
    for (final pack in packs) {
      expect(pack.entries, isNotEmpty, reason: '${pack.id} is empty');
    }
  });
}
