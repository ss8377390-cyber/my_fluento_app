import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_state_widgets.dart';
import '../data/challenge_repository.dart';

class Challenge30DScreen extends ConsumerWidget {
  const Challenge30DScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final challengeAsync = ref.watch(challenge30DaysProvider);
    final reportAsync = ref.watch(challengeReportProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('30-Day Fluency Challenge')),
      body: challengeAsync.when(
        loading: () =>
            const AppLoadingView(message: 'Loading 30-day program...'),
        error: (err, _) => AppErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(challenge30DaysProvider),
        ),
        data: (data) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: theme.colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.emoji_events_rounded),
                        const SizedBox(width: 8),
                        Text(
                          '${data.completedDays} / ${data.totalDays} Days Completed',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: data.completedDays / data.totalDays,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    const SizedBox(height: 10),
                    reportAsync.when(
                      loading: () => const SizedBox.shrink(),
                      error: (_, _) => const SizedBox.shrink(),
                      data: (rep) => Text(
                        '${rep.summary}\nRetention: ${rep.vocabularyRetentionPercent}% • Quiz Avg: ${rep.quizAveragePercent}% • Pronunciation Avg: ${rep.pronunciationAverageScore}%',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            ...data.days.map(
              (day) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: day.completed
                        ? AppColors.secondary.withValues(alpha: 0.2)
                        : (day.isWeeklyAssessment
                            ? AppColors.accent.withValues(alpha: 0.16)
                            : theme.colorScheme.surfaceContainerHighest),
                    child: day.completed
                        ? const Icon(Icons.check_rounded,
                            color: AppColors.secondary)
                        : Text('${day.day}'),
                  ),
                  title: Text(
                    'Day ${day.day}: ${day.title}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    day.isWeeklyAssessment
                        ? 'Weekly Assessment Milestone'
                        : '${day.vocabWordIds.length} words • Pronunciation • Quiz • Speaking',
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('1. Vocabulary: ${day.vocabWordIds.join(', ')}'),
                          const SizedBox(height: 4),
                          Text('2. Pronunciation: "${day.pronunciationPhrase}"'),
                          const SizedBox(height: 4),
                          Text('3. Exercise: ${day.vocabularyExercise}'),
                          const SizedBox(height: 4),
                          Text('4. Speaking: ${day.speakingPrompt}'),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              OutlinedButton(
                                onPressed: () => context.push(
                                  '/pronunciation?text=${Uri.encodeComponent(day.pronunciationPhrase)}',
                                ),
                                child: const Text('Practice Pronunciation'),
                              ),
                              OutlinedButton(
                                onPressed: () => context.push('/quiz'),
                                child: const Text('Take Quiz'),
                              ),
                              if (!day.completed)
                                ElevatedButton(
                                  onPressed: () async {
                                    await ref
                                        .read(challengeRepositoryProvider)
                                        .completeDay(day.day);
                                    ref.invalidate(challenge30DaysProvider);
                                    ref.invalidate(challengeReportProvider);
                                  },
                                  child: const Text('Mark Day Complete'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
