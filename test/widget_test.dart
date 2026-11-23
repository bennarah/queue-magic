import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue_magic/content/content_pack.dart';
import 'package:queue_magic/content/content_packs_provider.dart';
import 'package:queue_magic/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> openApp(WidgetTester tester) async {
    // Use a small fixed pack instead of loading the real asset files.
    await tester.pumpWidget(ProviderScope(
      overrides: [
        contentPacksProvider.overrideWith((ref) async => const [
              ContentPack(id: 'rides', name: 'Rides', entries: [
                PackEntry(word: 'Space Mountain'),
                PackEntry(word: 'Haunted Mansion'),
              ]),
            ]),
      ],
      child: const QueueMagicApp(),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('setup screen starts with 3 empty players and Start disabled',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await openApp(tester);

    expect(find.byType(TextField), findsNWidgets(3));
    final start = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(start.onPressed, isNull);
  });

  testWidgets('saved names are filled in and Start is enabled',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'imposter.playerNames': ['Bassma', 'Maya', 'Leo', 'Sam'],
    });
    await openApp(tester);

    expect(find.byType(TextField), findsNWidgets(4));
    expect(find.text('Maya'), findsOneWidget);
    final start = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(start.onPressed, isNotNull);
  });

  testWidgets('duplicate names block the start', (tester) async {
    SharedPreferences.setMockInitialValues({
      'imposter.playerNames': ['Bassma', 'Maya', 'maya'],
    });
    await openApp(tester);

    expect(find.text('Every player needs a different name.'), findsOneWidget);
  });
}
