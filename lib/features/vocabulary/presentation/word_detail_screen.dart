import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/app_state_widgets.dart';
import '../../../shared/widgets/audio_play_button.dart';
import '../data/vocabulary_repository.dart';
import '../domain/vocabulary_models.dart';
import 'vocabulary_controller.dart';

class WordDetailScreen extends ConsumerWidget {
  final String wordId;

  const WordDetailScreen({super.key, required this.wordId});

  Future<void> _toggleBookmark(WidgetRef ref, VocabularyEntry entry) async {
    await ref.read(vocabularyRepositoryProvider).setBookmark(
          entry.wordId,
          bookmarked: !entry.bookmarked,
        );
    ref.invalidate(wordDetailProvider(wordId));
    ref.invalidate(savedVocabularyProvider);
  }

  Future<void> _toggleLearned(WidgetRef ref, VocabularyEntry entry) async {
    await ref.read(vocabularyRepositoryProvider).markLearned(
          entry.wordId,
          learned: !entry.learned,
        );
    ref.invalidate(wordDetailProvider(wordId));
    ref.invalidate(dailyVocabularyProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wordAsync = ref.watch(wordDetailProvider(wordId));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Word Details')),
      body: wordAsync.when(
        loading: () => const AppLoadingView(message: 'Loading word details...'),
        error: (err, _) => AppErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(wordDetailProvider(wordId)),
        ),
        data: (entry) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Chip(label: Text(entry.partOfSpeech)),
                        const SizedBox(width: 8),
                        Chip(label: Text(entry.difficultyLevel.toUpperCase())),
                        const Spacer(),
                        IconButton(
                          icon: Icon(
                            entry.bookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: entry.bookmarked
                                ? theme.colorScheme.primary
                                : null,
                          ),
                          onPressed: () => _toggleBookmark(ref, entry),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      entry.word,
                      style: theme.textTheme.headlineLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      entry.phonetic,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        AudioPlayButton(
                          text: entry.word,
                          audioUrl: entry.audioUrl,
                          label: 'Listen',
                        ),
                        AudioPlayButton(
                          text: entry.word,
                          audioUrl: entry.audioUrl,
                          slow: true,
                          label: 'Slow Playback',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('English Meaning',
                        style: theme.textTheme.titleSmall),
                    const SizedBox(height: 6),
                    Text(entry.englishMeaning,
                        style: theme.textTheme.bodyLarge),
                    const SizedBox(height: 14),
                    Text('Tamil Meaning (தமிழ் பொருள்)',
                        style: theme.textTheme.titleSmall),
                    const SizedBox(height: 6),
                    Text(
                      entry.tamilMeaning,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (entry.exampleSentences.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Example Sentences',
                          style: theme.textTheme.titleSmall),
                      const SizedBox(height: 10),
                      ...entry.exampleSentences.map(
                        (ex) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(ex.sentence,
                                        style: theme.textTheme.bodyMedium),
                                    if (ex.sentenceTa.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Text(
                                        ex.sentenceTa,
                                        style:
                                            theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.secondary,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              AudioPlayButton(
                                text: ex.sentence,
                                audioUrl: ex.audioUrl,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (entry.synonyms.isNotEmpty || entry.antonyms.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (entry.synonyms.isNotEmpty) ...[
                        Text('Synonyms', style: theme.textTheme.titleSmall),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: entry.synonyms
                              .map((s) => Chip(label: Text(s)))
                              .toList(),
                        ),
                      ],
                      if (entry.antonyms.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Text('Antonyms', style: theme.textTheme.titleSmall),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          children: entry.antonyms
                              .map((a) => Chip(label: Text(a)))
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            if (entry.relatedWords.isNotEmpty) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Related Words', style: theme.textTheme.titleSmall),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: entry.relatedWords
                            .map(
                              (rw) => ActionChip(
                                label: Text(rw),
                                onPressed: () =>
                                    context.push('/word/${rw.toLowerCase()}'),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () => _toggleLearned(ref, entry),
              icon: Icon(
                entry.learned
                    ? Icons.check_circle_rounded
                    : Icons.check_circle_outline_rounded,
              ),
              label: Text(entry.learned ? 'Learned' : 'Mark as Learned'),
            ),
          ],
        ),
      ),
    );
  }
}
