import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/app_state_widgets.dart';
import '../data/pronunciation_repository.dart';

class PronunciationHistoryScreen extends ConsumerWidget {
  const PronunciationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(speechHistoryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Pronunciation History')),
      body: historyAsync.when(
        loading: () => const AppLoadingView(message: 'Loading history...'),
        error: (err, _) => AppErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(speechHistoryProvider),
        ),
        data: (data) {
          if (data.pronunciationHistory.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No pronunciation recordings yet. Complete your first practice to compare your progress over time.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                color: theme.colorScheme.primaryContainer,
                child: ListTile(
                  title: const Text('Average Pronunciation Score',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  trailing: Text(
                    '${data.averageScore.toStringAsFixed(1)}%',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...data.pronunciationHistory.map(
                (item) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(
                      item.referenceText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      'Accuracy ${item.accuracyScore}% • Locale ${item.locale}',
                    ),
                    trailing: Text(
                      '${item.overallScore.toStringAsFixed(0)}%',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
