import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_state_widgets.dart';
import '../../../shared/widgets/audio_play_button.dart';
import '../../../shared/widgets/fluento_mascot.dart';
import '../data/srs_repository.dart';

class SRSRevisionScreen extends ConsumerStatefulWidget {
  const SRSRevisionScreen({super.key});

  @override
  ConsumerState<SRSRevisionScreen> createState() => _SRSRevisionScreenState();
}

class _SRSRevisionScreenState extends ConsumerState<SRSRevisionScreen> {
  bool _revealed = false;
  bool _submitting = false;

  Future<void> _gradeWord(String wordId, int quality) async {
    setState(() => _submitting = true);
    try {
      await ref.read(srsRepositoryProvider).submitReview(wordId, quality);
      if (mounted) {
        setState(() {
          _revealed = false;
          _submitting = false;
        });
        ref.invalidate(srsDueProvider);
      }
    } catch (_) {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final srsAsync = ref.watch(srsDueProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Spaced Repetition Revision')),
      body: srsAsync.when(
        loading: () =>
            const AppLoadingView(message: 'Loading revision queue...'),
        error: (err, _) => AppErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(srsDueProvider),
        ),
        data: (data) {
          if (data.dueWords.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const FluentoMascot(
                      size: 110,
                      message: 'All caught up on revisions!',
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Retention Rate: ${data.retentionPercent}%',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Mastered: ${data.masteredCount} • Words learned or bookmarked will appear here when due.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          final card = data.dueWords.first;
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${data.totalDue} words due • Retention: ${data.retentionPercent}%',
                  style: theme.textTheme.labelLarge,
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (card.difficult || card.lapses > 0)
                            Chip(
                              label: const Text('Priority Revision'),
                              backgroundColor:
                                  AppColors.warning.withValues(alpha: 0.2),
                            ),
                          const SizedBox(height: 12),
                          Text(
                            card.word,
                            style: theme.textTheme.headlineLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            card.phonetic,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          AudioPlayButton(text: card.word, label: 'Listen'),
                          const SizedBox(height: 24),
                          if (_revealed) ...[
                            Text(
                              card.englishMeaning,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              card.tamilMeaning,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: theme.colorScheme.secondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ] else
                            OutlinedButton(
                              onPressed: () =>
                                  setState(() => _revealed = true),
                              child: const Text('Reveal Meaning'),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_revealed)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _submitting
                              ? null
                              : () => _gradeWord(card.wordId, 1),
                          child: const Text('Forgot'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _submitting
                              ? null
                              : () => _gradeWord(card.wordId, 3),
                          child: const Text('Hard'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _submitting
                              ? null
                              : () => _gradeWord(card.wordId, 4),
                          child: const Text('Good'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                          ),
                          onPressed: _submitting
                              ? null
                              : () => _gradeWord(card.wordId, 5),
                          child: const Text('Easy'),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
