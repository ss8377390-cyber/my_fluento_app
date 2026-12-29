import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/app_state_widgets.dart';
import '../../../shared/widgets/audio_play_button.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/vocabulary_repository.dart';
import '../domain/vocabulary_models.dart';
import 'vocabulary_controller.dart';

class DailyWordsScreen extends ConsumerStatefulWidget {
  const DailyWordsScreen({super.key});

  @override
  ConsumerState<DailyWordsScreen> createState() => _DailyWordsScreenState();
}

class _DailyWordsScreenState extends ConsumerState<DailyWordsScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _toggleLearned(VocabularyEntry entry) async {
    await ref.read(vocabularyRepositoryProvider).markLearned(
          entry.wordId,
          learned: !entry.learned,
        );
    ref.invalidate(dailyVocabularyProvider);
  }

  Future<void> _toggleBookmark(VocabularyEntry entry) async {
    await ref.read(vocabularyRepositoryProvider).setBookmark(
          entry.wordId,
          bookmarked: !entry.bookmarked,
          difficult: !entry.bookmarked ? entry.difficult : false,
        );
    ref.invalidate(dailyVocabularyProvider);
    ref.invalidate(savedVocabularyProvider);
  }

  Future<void> _toggleDifficult(VocabularyEntry entry) async {
    await ref.read(vocabularyRepositoryProvider).setBookmark(
          entry.wordId,
          bookmarked: true,
          difficult: !entry.difficult,
        );
    ref.invalidate(dailyVocabularyProvider);
    ref.invalidate(savedVocabularyProvider);
  }

  @override
  Widget build(BuildContext context) {
    final dailyAsync = ref.watch(dailyVocabularyProvider);
    final lang = ref.watch(authControllerProvider).preferredLanguage;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's 10 Words"),
      ),
      body: dailyAsync.when(
        loading: () =>
            const AppLoadingView(message: "Loading today's vocabulary..."),
        error: (err, _) => AppErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(dailyVocabularyProvider),
        ),
        data: (data) {
          if (data.words.isEmpty) {
            return const Center(
              child: Text('No daily vocabulary words available right now.'),
            );
          }

          return Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: LinearProgressIndicator(
                        value: data.totalCount == 0
                            ? 0
                            : data.learnedCount / data.totalCount,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${data.learnedCount}/${data.totalCount} Learned',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: data.words.length,
                  onPageChanged: (idx) => setState(() => _currentIndex = idx),
                  itemBuilder: (context, idx) {
                    final word = data.words[idx];
                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Chip(
                                    label: Text(word.partOfSpeech),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  const SizedBox(width: 8),
                                  Chip(
                                    label: Text(
                                        word.difficultyLevel.toUpperCase()),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    tooltip: 'Bookmark word',
                                    icon: Icon(
                                      word.bookmarked
                                          ? Icons.bookmark_rounded
                                          : Icons.bookmark_border_rounded,
                                      color: word.bookmarked
                                          ? theme.colorScheme.primary
                                          : null,
                                    ),
                                    onPressed: () => _toggleBookmark(word),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                word.word,
                                style: theme.textTheme.headlineLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                word.phonetic,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Wrap(
                                spacing: 10,
                                children: [
                                  AudioPlayButton(
                                    text: word.word,
                                    audioUrl: word.audioUrl,
                                    label: 'Listen',
                                  ),
                                  AudioPlayButton(
                                    text: word.word,
                                    audioUrl: word.audioUrl,
                                    slow: true,
                                    label: 'Slow',
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'Meaning',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                word.englishMeaning,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (lang == 'ta' ||
                                  word.tamilMeaning.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  word.tamilMeaning,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.secondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 18),
                              if (word.exampleSentences.isNotEmpty) ...[
                                Text(
                                  'Example',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: theme
                                        .colorScheme.surfaceContainerHighest
                                        .withValues(alpha: 0.5),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          word.exampleSentences.first.sentence,
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                      ),
                                      AudioPlayButton(
                                        text: word
                                            .exampleSentences.first.sentence,
                                        audioUrl: word
                                            .exampleSentences.first.audioUrl,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const Spacer(),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => _toggleDifficult(word),
                                      icon: Icon(
                                        word.difficult
                                            ? Icons.flag_rounded
                                            : Icons.outlined_flag_rounded,
                                      ),
                                      label: Text(
                                        word.difficult ? 'Difficult' : 'Flag',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () => _toggleLearned(word),
                                      icon: Icon(
                                        word.learned
                                            ? Icons.check_circle_rounded
                                            : Icons.check_circle_outline_rounded,
                                      ),
                                      label: Text(
                                        word.learned ? 'Learned' : 'Mark Learned',
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: () =>
                                    context.push('/word/${word.wordId}'),
                                child: const Text(
                                    'View Synonyms, Antonyms & Full Details'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      onPressed: _currentIndex > 0
                          ? () => _pageController.previousPage(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOut,
                              )
                          : null,
                      icon: const Icon(Icons.arrow_back_rounded),
                      label: const Text('Previous'),
                    ),
                    Text('${_currentIndex + 1} / ${data.words.length}'),
                    TextButton.icon(
                      onPressed: _currentIndex < data.words.length - 1
                          ? () => _pageController.nextPage(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOut,
                              )
                          : null,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('Next'),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
