import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../content/content_pack.dart';
import '../../content/content_packs_provider.dart';
import 'imposter_controller.dart';
import 'imposter_game_screen.dart';
import 'imposter_round.dart';
import 'player_names_store.dart';

/// Enter player names, pick word packs, and start a game.
class ImposterSetupScreen extends ConsumerStatefulWidget {
  const ImposterSetupScreen({super.key});

  @override
  ConsumerState<ImposterSetupScreen> createState() =>
      _ImposterSetupScreenState();
}

class _ImposterSetupScreenState extends ConsumerState<ImposterSetupScreen> {
  final List<TextEditingController> _nameFields = [];
  final Set<String> _selectedPacks = {...bundledPackIds};
  bool _namesLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadSavedNames();
  }

  @override
  void dispose() {
    for (final field in _nameFields) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _loadSavedNames() async {
    final saved = await ref.read(playerNamesStoreProvider).load();
    if (!mounted) return;
    setState(() {
      final names = saved.length >= ImposterRound.minPlayers
          ? saved
          : List.filled(ImposterRound.minPlayers, '');
      for (final name in names) {
        _nameFields.add(_newField(name));
      }
      _namesLoaded = true;
    });
  }

  TextEditingController _newField(String text) {
    final field = TextEditingController(text: text);
    // Redraw on every keystroke so the Start button updates.
    field.addListener(() => setState(() {}));
    return field;
  }

  void _addPlayer() => setState(() => _nameFields.add(_newField('')));

  void _removePlayer(int index) {
    final removed = _nameFields.removeAt(index);
    setState(() {});
    // Dispose after the frame, once its text field is gone from the screen.
    WidgetsBinding.instance.addPostFrameCallback((_) => removed.dispose());
  }

  List<String> get _names => _nameFields.map((f) => f.text.trim()).toList();

  /// Why the game can't start yet, or null if it can.
  String? get _problem {
    final names = _names;
    if (names.any((n) => n.isEmpty)) {
      return 'Fill in every name, or remove the empty rows.';
    }
    if (names.map((n) => n.toLowerCase()).toSet().length != names.length) {
      return 'Every player needs a different name.';
    }
    if (_selectedPacks.isEmpty) {
      return 'Pick at least one word pack.';
    }
    return null;
  }

  Future<void> _start(List<ContentPack> packs) async {
    final names = _names;
    await ref.read(playerNamesStoreProvider).save(names);
    final words = packs
        .where((p) => _selectedPacks.contains(p.id))
        .expand((p) => p.entries)
        .toList();
    ref.read(imposterProvider.notifier).startGame(players: names, words: words);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ImposterGameScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final packs = ref.watch(contentPacksProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Imposter')),
      body: packs.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Could not load words: $error')),
        data: (packs) => _namesLoaded
            ? _buildForm(context, packs)
            : const Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _buildForm(BuildContext context, List<ContentPack> packs) {
    final theme = Theme.of(context);
    final problem = _problem;
    final canRemove = _nameFields.length > ImposterRound.minPlayers;
    final canAdd = _nameFields.length < ImposterRound.maxPlayers;

    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Players (${_nameFields.length}/${ImposterRound.maxPlayers})',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < _nameFields.length; i++)
                  Padding(
                    // Keeps each text field tied to its own name when a
                    // row above it is removed.
                    key: ObjectKey(_nameFields[i]),
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _nameFields[i],
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: 'Player ${i + 1}',
                              border: const OutlineInputBorder(),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove player',
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: canRemove ? () => _removePlayer(i) : null,
                        ),
                      ],
                    ),
                  ),
                if (canAdd)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _addPlayer,
                      icon: const Icon(Icons.add),
                      label: const Text('Add player'),
                    ),
                  ),
                const SizedBox(height: 24),
                Text('Word packs', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final pack in packs)
                      FilterChip(
                        label: Text(pack.name),
                        selected: _selectedPacks.contains(pack.id),
                        onSelected: (on) => setState(() {
                          if (on) {
                            _selectedPacks.add(pack.id);
                          } else {
                            _selectedPacks.remove(pack.id);
                          }
                        }),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (problem != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(problem, style: theme.textTheme.bodySmall),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: problem == null ? () => _start(packs) : null,
                    child: const Text('Start game'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
