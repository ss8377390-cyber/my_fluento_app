import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_state_widgets.dart';
import '../../../shared/widgets/fluento_mascot.dart';
import '../data/dashboard_repository.dart';

class HomeDashboardScreen extends ConsumerWidget {
  final ValueChanged<int> onSwitchTab;

  const HomeDashboardScreen({super.key, required this.onSwitchTab});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashAsync = ref.watch(dashboardSummaryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: dashAsync.when(
          loading: () =>
              const AppLoadingView(message: 'Loading your dashboard...'),
          error: (err, _) => AppErrorView(
            message: err.toString(),
            onRetry: () => ref.invalidate(dashboardSummaryProvider),
          ),
          data: (data) => RefreshIndicator(
            onRefresh: () async => ref.invalidate(dashboardSummaryProvider),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Header
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Text(
                        data.displayName.isNotEmpty
                            ? data.displayName[0].toUpperCase()
                            : 'F',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hi, ${data.displayName}!',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            '${data.learningLevel.toUpperCase()} • Goal: ${data.dailyGoalMinutes} min/day',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const FluentoMascot(size: 52),
                  ],
                ),
                const SizedBox(height: 18),

                // Stats grid
                Row(
                  children: [
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.local_fire_department_rounded,
                        color: AppColors.warning,
                        label: 'Streak',
                        value: '${data.dailyStreak} days',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.menu_book_rounded,
                        color: AppColors.primary,
                        label: 'Words Learned',
                        value: '${data.totalWordsLearned}',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MetricCard(
                        icon: Icons.graphic_eq_rounded,
                        color: AppColors.secondary,
                        label: 'Pronunciation',
                        value: data.pronunciationScoreAvg > 0
                            ? '${data.pronunciationScoreAvg}%'
                            : 'New',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Daily Vocab & Speaking Progress
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Today's Progress",
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Vocabulary Completion'),
                            Text(
                              '${data.todayVocabLearned}/${data.todayVocabTotal}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: data.todayVocabTotal == 0
                              ? 0
                              : data.todayVocabLearned / data.todayVocabTotal,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Speaking Sessions Completed'),
                            Text(
                              '${data.speakingPracticeCompleted}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Weekly Progress Bar Chart
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Weekly Learning Activity',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 90,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: data.weeklyActivity.map((pt) {
                              final heightFactor =
                                  (pt.wordsLearned / 10).clamp(0.12, 1.0);
                              return Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Container(
                                    width: 20,
                                    height: 54 * heightFactor,
                                    decoration: BoxDecoration(
                                      color: pt.wordsLearned > 0
                                          ? theme.colorScheme.primary
                                          : theme.colorScheme.outlineVariant,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(pt.day,
                                      style: theme.textTheme.labelSmall),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                Text(
                  'Quick Actions',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                _ActionTile(
                  icon: Icons.auto_stories_rounded,
                  color: AppColors.primary,
                  title: "Today's 10 Words",
                  subtitle:
                      '${data.todayVocabLearned}/${data.todayVocabTotal} completed today',
                  onTap: () => context.push('/daily-words'),
                ),
                _ActionTile(
                  icon: Icons.mic_rounded,
                  color: AppColors.secondary,
                  title: 'Practice Your Pronunciation',
                  subtitle: 'Record & analyze phoneme accuracy',
                  onTap: () => context.push('/pronunciation'),
                ),
                _ActionTile(
                  icon: Icons.smart_toy_rounded,
                  color: AppColors.accent,
                  title: 'Talk With AI Tutor',
                  subtitle: 'Interviews, office meetings & daily chat',
                  onTap: () => context.push('/ai-tutor'),
                ),
                _ActionTile(
                  icon: Icons.quiz_rounded,
                  color: AppColors.warning,
                  title: 'Daily Quiz',
                  subtitle: 'Test meanings, synonyms & usage',
                  onTap: () => context.push('/quiz'),
                ),
                _ActionTile(
                  icon: Icons.play_circle_fill_rounded,
                  color: AppColors.primary,
                  title: 'Continue Learning',
                  subtitle: 'Spaced repetition & saved words',
                  onTap: () => context.push('/srs'),
                ),
                _ActionTile(
                  icon: Icons.emoji_events_rounded,
                  color: AppColors.secondary,
                  title: '30-Day Challenge',
                  subtitle:
                      'Day ${data.challengeDay} of ${data.challengeTotalDays}',
                  onTap: () => context.push('/challenge-30d'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _MetricCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: theme.textTheme.labelSmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.14),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
