import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_strings.dart';
import '../../../shared/widgets/app_state_widgets.dart';
import '../../../shared/widgets/fluento_mascot.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user_models.dart';
import '../../auth/presentation/auth_controller.dart';

class LevelAssessmentScreen extends ConsumerStatefulWidget {
  const LevelAssessmentScreen({super.key});

  @override
  ConsumerState<LevelAssessmentScreen> createState() =>
      _LevelAssessmentScreenState();
}

class _LevelAssessmentScreenState
    extends ConsumerState<LevelAssessmentScreen> {
  List<AssessmentQuestion> _questions = [];
  bool _loading = true;
  bool _submitting = false;
  String? _error;
  int _currentIndex = 0;
  final Map<String, int> _answers = {};
  int _speakingConfidence = 3;
  LevelAssessmentResult? _result;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list =
          await ref.read(authRepositoryProvider).fetchAssessmentQuestions();
      setState(() {
        _questions = list;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _submit() async {
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final res = await ref.read(authRepositoryProvider).submitAssessment(
            answers: _answers,
            speakingConfidence: _speakingConfidence,
          );
      setState(() {
        _result = res;
        _submitting = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _submitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(authControllerProvider).preferredLanguage;
    final theme = Theme.of(context);

    if (_loading) {
      return const Scaffold(
        body: AppLoadingView(message: 'Preparing your level assessment...'),
      );
    }

    if (_error != null && _questions.isEmpty) {
      return Scaffold(
        body: AppErrorView(message: _error!, onRetry: _loadQuestions),
      );
    }

    if (_result != null) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FluentoMascot(
                  size: 110,
                  message:
                      'Your level: ${_result!.assignedLevel.toUpperCase()}',
                ),
                const SizedBox(height: 24),
                Text(
                  '${_result!.score} / ${_result!.totalQuestions} Correct (${_result!.accuracyPercent}%)',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  lang == 'ta' ? _result!.summaryTa : _result!.summary,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    _result!.disclaimer,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: 28),
                ElevatedButton(
                  onPressed: () => ref
                      .read(authControllerProvider.notifier)
                      .refreshProfileAndEnterHome(),
                  child: const Text('Go to Home Dashboard'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final isConfidenceStep = _currentIndex >= _questions.length;
    final totalSteps = _questions.length + 1;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get('assessment_title', lang: lang)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(
                value: (_currentIndex + 1) / totalSteps,
                borderRadius: BorderRadius.circular(8),
              ),
              const SizedBox(height: 8),
              Text(
                'Step ${_currentIndex + 1} of $totalSteps',
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: 20),
              if (!isConfidenceStep) ...[
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _questions[_currentIndex].prompt,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (lang == 'ta' &&
                            _questions[_currentIndex].promptTa.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            _questions[_currentIndex].promptTa,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        ...List.generate(
                          _questions[_currentIndex].options.length,
                          (idx) {
                            final qId = _questions[_currentIndex].id;
                            final selected = _answers[qId] == idx;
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
                                onPressed: () =>
                                    setState(() => _answers[qId] = idx),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    _questions[_currentIndex].options[idx],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed:
                      _answers.containsKey(_questions[_currentIndex].id)
                          ? () => setState(() => _currentIndex++)
                          : null,
                  child: const Text('Next'),
                ),
              ] else ...[
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const FluentoMascot(
                        size: 90,
                        message: 'One last question!',
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'How confident do you feel speaking English right now?',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Slider(
                        value: _speakingConfidence.toDouble(),
                        min: 1,
                        max: 5,
                        divisions: 4,
                        label: '$_speakingConfidence / 5',
                        onChanged: (v) =>
                            setState(() => _speakingConfidence = v.round()),
                      ),
                      Text(
                        'Confidence: $_speakingConfidence / 5',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppStrings.get('assessment_disclaimer', lang: lang),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      _error!,
                      style: TextStyle(color: theme.colorScheme.error),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Complete Assessment'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
