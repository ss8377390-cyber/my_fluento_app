import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/app_state_widgets.dart';
import '../../../shared/widgets/audio_play_button.dart';
import '../data/vocabulary_repository.dart';
import '../domain/vocabulary_models.dart';
import 'vocabulary_controller.dart';

class VocabularyHubScreen extends ConsumerStatefulWidget {
  const VocabularyHubScreen({super.key});

  @override
  ConsumerState<VocabularyHubScreen> createState() =>
      _VocabularyHubScreenState();
}

class _VocabularyHubScreenState extends ConsumerState<VocabularyHubScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchCtrl = TextEditingController();
  DictionarySearchResult? _searchResult;
  List<String> _suggestions = [];
  bool _searching = false;
  String? _searchError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _onSearchChanged(String value) async {
    if (value.trim().isEmpty) {
      setState(() => _suggestions = []);
      return;
    }
    try {
      final list =
          await ref.read(vocabularyRepositoryProvider).fetchSuggestions(value);
      if (mounted) setState(() => _suggestions = list);
    } catch (_) {}
  }

  Future<void> _performSearch(String query) async {
    setState(() {
      _searching = true;
      _searchError = null;
      _suggestions = [];
    });
    try {
      final res =
          await ref.read(vocabularyRepositoryProvider).searchDictionary(query);
      if (mounted) {
        setState(() {
          _searchResult = res;
          _searching = false;
        });
        ref.invalidate(searchHistoryProvider);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _searchError = e.toString();
          _searching = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dailyAsync = ref.watch(dailyVocabularyProvider);
    final savedAsync = ref.watch(savedVocabularyProvider);
    final historyAsync = ref.watch(searchHistoryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vocabulary & Dictionary'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: "Today's 10"),
            Tab(text: 'Dictionary'),
            Tab(text: 'Saved'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Today's 10 Words overview
          dailyAsync.when(
            loading: () => const AppLoadingView(message: 'Loading daily words...'),
            error: (err, _) => AppErrorView(
              message: err.toString(),
              onRetry: () => ref.invalidate(dailyVocabularyProvider),
            ),
            data: (data) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: theme.colorScheme.primaryContainer,
                  child: ListTile(
                    title: Text(
                      "Today's 10 Words (${data.learnedCount}/${data.totalCount} learned)",
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text(
                        'Open interactive learning cards with audio & examples'),
                    trailing: FilledButton(
                      onPressed: () => context.push('/daily-words'),
                      child: const Text('Study'),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.replay_circle_filled_rounded),
                    title: const Text('Spaced Repetition Revision',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: const Text(
                        'Review due & difficult words scheduled for retention'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/srs'),
                  ),
                ),
                const SizedBox(height: 12),
                ...data.words.map((w) => _WordListTile(entry: w)),
              ],
            ),
          ),

          // Tab 2: Dictionary Search + Suggestions + History
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: 'Search English or Tamil word...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() {
                              _searchResult = null;
                              _suggestions = [];
                            });
                          },
                        )
                      : null,
                ),
                onChanged: _onSearchChanged,
                onSubmitted: _performSearch,
              ),
              if (_suggestions.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _suggestions
                      .map(
                        (s) => ActionChip(
                          label: Text(s),
                          onPressed: () {
                            _searchCtrl.text = s;
                            _performSearch(s);
                          },
                        ),
                      )
                      .toList(),
                ),
              ],
              const SizedBox(height: 16),
              if (_searching)
                const AppLoadingView(message: 'Searching dictionary...')
              else if (_searchError != null)
                AppErrorView(
                  message: _searchError!,
                  onRetry: () => _performSearch(_searchCtrl.text),
                )
              else if (_searchResult != null) ...[
                if (_searchResult!.results.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('No matching words found.')),
                  )
                else
                  ..._searchResult!.results.map((w) => _WordListTile(entry: w)),
              ] else ...[
                Text('Recent Searches', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                historyAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (history) => history.isEmpty
                      ? const Text('Search any word to build your history.')
                      : Wrap(
                          spacing: 8,
                          children: history
                              .map(
                                (q) => ActionChip(
                                  avatar: const Icon(Icons.history_rounded,
                                      size: 16),
                                  label: Text(q),
                                  onPressed: () {
                                    _searchCtrl.text = q;
                                    _performSearch(q);
                                  },
                                ),
                              )
                              .toList(),
                        ),
                ),
              ],
            ],
          ),

          // Tab 3: Bookmarked & Difficult Words
          savedAsync.when(
            loading: () =>
                const AppLoadingView(message: 'Loading saved words...'),
            error: (err, _) => AppErrorView(
              message: err.toString(),
              onRetry: () => ref.invalidate(savedVocabularyProvider),
            ),
            data: (words) => words.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No bookmarked or difficult words yet. Tap the bookmark icon on any word to save it for revision.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: words.length,
                    itemBuilder: (_, idx) => _WordListTile(entry: words[idx]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _WordListTile extends StatelessWidget {
  final VocabularyEntry entry;

  const _WordListTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: () => context.push('/word/${entry.wordId}'),
        title: Row(
          children: [
            Text(
              entry.word,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 8),
            Text(
              entry.phonetic,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        subtitle: Text(
          '${entry.englishMeaning}\n${entry.tamilMeaning}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: AudioPlayButton(
          text: entry.word,
          audioUrl: entry.audioUrl,
        ),
      ),
    );
  }
}
