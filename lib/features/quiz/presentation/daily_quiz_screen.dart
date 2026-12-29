import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_state_widgets.dart';
import '../../../shared/widgets/audio_play_button.dart';
import '../../../shared/widgets/fluento_mascot.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/quiz_repository.dart';
import '../domain/quiz_models.dart';

class DailyQuizScreen extends ConsumerStatefulWidget {
  const DailyQuizScreen({super.key});

  @override
  ConsumerState<DailyQuizScreen> createState() => _DailyQuizScreenState();
}

class _DailyQuizScreenState extends ConsumerState<DailyQuizScreen> {
  DailyQuizData? _quiz;
  bool _loading = true;
  bool _submitting = false;
  String? _error;
  int _currentIndex = 0;
  final Map<String, int> _answers = {};
  QuizSubmitResult? _result;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  Future<void> _loadQuiz({List<String>? retryIds}) async {
    setState(() {
      _loading = true;
      _error = null;
      _result = null;
      _currentIndex = 0;
      _answers.clear();
    });
    try {
      final repo = ref.read(quizRepositoryProvider);
      final data = retryIds != null && retryIds.isNotEmpty
          ? await repo.buildRetryQuiz(retryIds)
          : await repo.fetchDailyQuiz();
      if (mounted) {
        setState(() {
          _quiz = data;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  Future<void> _submitQuiz() async {
    if (_quiz == null) return;
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final res = await ref.read(quizRepositoryProvider).submitQuiz(
            quizId: _quiz!.quizId,
            answers: _answers,
          );
      if (mounted) {
        setState(() {
          _result = res;
          _submitting = false;
        });
        ref.invalidate(quizHistoryProvider);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(authControllerProvider).preferredLanguage;
    final theme = Theme.of(context);

    if (_loading) {
      return const Scaffold(
        body: AppLoadingView(message: 'Generating your vocabulary quiz...'),
      );
    }

    if (_error != null && _quiz == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Daily Quiz')),
        body: AppErrorView(message: _error!, onRetry: _loadQuiz),
      );
    }

    if (_result != null) {
      final res = _result!;
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz Results')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Center(
              child: FluentoMascot(
                size: 96,
                message:
                    'You scored ${res.score}/${res.total} (+${res.xpEarned} XP)!',
              ),
            ),
            if (res.newlyUnlockedBadges.isNotEmpty) ...[
              const SizedBox(height: 14),
              Card(
                color: theme.colorScheme.secondaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    'New Badge Unlocked: ${res.newlyUnlockedBadges.join(', ')}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            if (res.incorrectQuestionIds.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: ElevatedButton.icon(
                  onPressed: () => _loadQuiz(retryIds: res.incorrectQuestionIds),
                  icon: const Icon(Icons.replay_rounded),
                  label: Text(
                    'Retry ${res.incorrectQuestionIds.length} Missed Questions',
                  ),
                ),
              ),
            ...res.feedback.map(
              (fb) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            fb.isCorrect
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            color: fb.isCorrect
                                ? AppColors.secondary
                                : AppColors.error,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              fb.prompt,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Correct Answer: ${fb.options[fb.correctIndex]}',
                        style: const TextStyle(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(fb.explanation),
                      if (lang == 'ta' && fb.explanationTa.isNotEmpty)
                        Text(
                          fb.explanationTa,
                          style: TextStyle(color: theme.colorScheme.primary),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => _loadQuiz(),
              child: const Text('Start New Quiz'),
            ),
          ],
        ),
      );
    }

    final questions = _quiz!.questions;
    final q = questions[_currentIndex];
    final isLast = _currentIndex == questions.length - 1;

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Quiz')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(
                value: (_currentIndex + 1) / questions.length,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 8),
              Text(
                'Question ${_currentIndex + 1} of ${questions.length}',
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        q.prompt,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (q.audioText.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            AudioPlayButton(
                              text: q.audioText,
                              label: 'Play Audio',
                            ),
                            const SizedBox(width: 10),
                            AudioPlayButton(
                              text: q.audioText,
                              slow: true,
                              label: 'Slow',
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 20),
                      ...List.generate(
                        q.options.length,
                        (idx) {
                          final selected = _answers[q.questionId] == idx;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: selected
                                    ? theme.colorScheme.primaryContainer
                                    : null,
                                side: BorderSide(
                                  color: selected
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.outlineVariant,
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              onPressed: () => setState(
                                () => _answers[q.questionId] = idx,
                              ),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Text(q.options[idx]),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _error!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
              ElevatedButton(
                onPressed: !_answers.containsKey(q.questionId) || _submitting
                    ? null
                    : () {
                        if (isLast) {
                          _submitQuiz();
                        } else {
                          setState(() => _currentIndex++);
                        }
                      },
                child: _submitting
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(isLast ? 'Submit Quiz' : 'Next Question'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
