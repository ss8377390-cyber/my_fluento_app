import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_state_widgets.dart';
import '../../challenge_30d/data/challenge_repository.dart';
import '../data/progress_repository.dart';

class ProgressAnalyticsScreen extends ConsumerStatefulWidget {
  const ProgressAnalyticsScreen({super.key});

  @override
  ConsumerState<ProgressAnalyticsScreen> createState() =>
      _ProgressAnalyticsScreenState();
}

class _ProgressAnalyticsScreenState
    extends ConsumerState<ProgressAnalyticsScreen> {
  bool _showMonthly = false;

  @override
  Widget build(BuildContext context) {
    final analyticsAsync = ref.watch(progressAnalyticsProvider);
    final weeklyAsync = ref.watch(weeklyProgressProvider);
    final monthlyAsync = ref.watch(monthlyProgressProvider);
    final recsAsync = ref.watch(recommendationsProvider);
    final badgesAsync = ref.watch(achievementsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Progress & Analytics')),
      body: analyticsAsync.when(
        loading: () => const AppLoadingView(message: 'Loading analytics...'),
        error: (err, _) => AppErrorView(
          message: err.toString(),
          onRetry: () {
            ref.invalidate(progressAnalyticsProvider);
            ref.invalidate(weeklyProgressProvider);
            ref.invalidate(monthlyProgressProvider);
            ref.invalidate(recommendationsProvider);
          },
        ),
        data: (a) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(progressAnalyticsProvider);
            ref.invalidate(weeklyProgressProvider);
            ref.invalidate(monthlyProgressProvider);
            ref.invalidate(recommendationsProvider);
            ref.invalidate(achievementsProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Separate metrics grid (never conflating retention, quiz accuracy, or pronunciation)
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.55,
                children: [
                  _StatTile(
                    label: 'Words Learned',
                    value: '${a.totalWordsLearned}',
                    icon: Icons.menu_book_rounded,
                    color: AppColors.primary,
                  ),
                  _StatTile(
                    label: 'Vocab Retention',
                    value: '${a.vocabularyRetentionPercent}%',
                    icon: Icons.psychology_rounded,
                    color: AppColors.secondary,
                  ),
                  _StatTile(
                    label: 'Quiz Accuracy Avg',
                    value: '${a.quizAveragePercent}%',
                    icon: Icons.quiz_rounded,
                    color: AppColors.warning,
                  ),
                  _StatTile(
                    label: 'Pronunciation Avg',
                    value: '${a.pronunciationAverageScore}%',
                    icon: Icons.graphic_eq_rounded,
                    color: AppColors.accent,
                  ),
                  _StatTile(
                    label: 'Speaking Time',
                    value: '${a.speakingPracticeMinutes} min',
                    icon: Icons.mic_rounded,
                    color: AppColors.primary,
                  ),
                  _StatTile(
                    label: 'Streak / XP',
                    value: '${a.dailyStreak}d • ${a.xpPoints} XP',
                    icon: Icons.local_fire_department_rounded,
                    color: AppColors.warning,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Weekly / Monthly Activity Chart
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _showMonthly
                                ? 'Monthly Progress'
                                : 'Weekly Activity',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SegmentedButton<bool>(
                            segments: const [
                              ButtonSegment(value: false, label: Text('Week')),
                              ButtonSegment(value: true, label: Text('Month')),
                            ],
                            selected: {_showMonthly},
                            onSelectionChanged: (s) =>
                                setState(() => _showMonthly = s.first),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (!_showMonthly)
                        weeklyAsync.when(
                          loading: () => const LinearProgressIndicator(),
                          error: (_, _) =>
                              const Text('Unable to load weekly chart.'),
                          data: (w) => _InteractiveBarChart(
                            points: w.days
                                .map((d) => (d.day, d.wordsLearned))
                                .toList(),
                          ),
                        )
                      else
                        monthlyAsync.when(
                          loading: () => const LinearProgressIndicator(),
                          error: (_, _) =>
                              const Text('Unable to load monthly chart.'),
                          data: (m) => _InteractiveBarChart(
                            points: m.weeks
                                .map((d) => (d.day, d.wordsLearned))
                                .toList(),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Personalized Learning Recommendations
              Text(
                'Recommended For You',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              recsAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => const SizedBox.shrink(),
                data: (recData) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recData.basedOnSummary,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...recData.recommendations.map(
                      (r) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(r.title,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text(r.reason),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.push(r.actionRoute),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Achievements
              Text(
                'Achievements & Badges',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              badgesAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (_, _) => const SizedBox.shrink(),
                data: (badges) => Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: badges
                      .map(
                        (b) => Chip(
                          avatar: Icon(
                            b.unlocked
                                ? Icons.verified_rounded
                                : Icons.lock_outline_rounded,
                            size: 18,
                            color: b.unlocked ? AppColors.secondary : null,
                          ),
                          label: Text(b.title),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const Spacer(),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _InteractiveBarChart extends StatefulWidget {
  final List<(String, int)> points;

  const _InteractiveBarChart({required this.points});

  @override
  State<_InteractiveBarChart> createState() => _InteractiveBarChartState();
}

class _InteractiveBarChartState extends State<_InteractiveBarChart> {
  int? _selectedIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxVal = widget.points.fold<int>(
      1,
      (prev, e) => e.$2 > prev ? e.$2 : prev,
    );

    return Column(
      children: [
        if (_selectedIndex != null && _selectedIndex! < widget.points.length)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              '${widget.points[_selectedIndex!].$1}: ${widget.points[_selectedIndex!].$2} words learned',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        SizedBox(
          height: 110,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(widget.points.length, (idx) {
              final pt = widget.points[idx];
              final ratio = (pt.$2 / maxVal).clamp(0.1, 1.0);
              final selected = _selectedIndex == idx;
              return GestureDetector(
                onTap: () => setState(() => _selectedIndex = idx),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 24,
                      height: 76 * ratio,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.secondary
                            : (pt.$2 > 0
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outlineVariant),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(pt.$1, style: theme.textTheme.labelSmall),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
