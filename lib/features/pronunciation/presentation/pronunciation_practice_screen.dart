import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/services/cross_platform_recorder.dart';
import '../../../shared/widgets/app_state_widgets.dart';
import '../../../shared/widgets/audio_play_button.dart';
import '../data/pronunciation_repository.dart';
import '../domain/pronunciation_models.dart';

class PronunciationPracticeScreen extends ConsumerStatefulWidget {
  final String? initialText;

  const PronunciationPracticeScreen({super.key, this.initialText});

  @override
  ConsumerState<PronunciationPracticeScreen> createState() =>
      _PronunciationPracticeScreenState();
}

class _PronunciationPracticeScreenState
    extends ConsumerState<PronunciationPracticeScreen> {
  final CrossPlatformAudioRecorder _recorder = CrossPlatformAudioRecorder();
  int _selectedPromptIndex = 0;
  String _locale = 'en-US';
  bool _isRecording = false;
  bool _isAnalyzing = false;
  int _secondsElapsed = 0;
  Timer? _timer;
  PronunciationResult? _latestResult;
  String? _errorMessage;

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _toggleRecording(String targetText) async {
    if (_isRecording) {
      await _stopAndAnalyze(targetText);
      return;
    }

    try {
      final permError = await _recorder.ensureMicPermissionAndStart();
      if (permError != null) {
        setState(() => _errorMessage = permError);
        return;
      }

      setState(() {
        _isRecording = true;
        _secondsElapsed = 0;
        _errorMessage = null;
        _latestResult = null;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _secondsElapsed++);
      });
    } catch (e) {
      setState(() {
        _errorMessage =
            'Unable to start audio recording on this device ($e). Please check microphone access and try again.';
      });
    }
  }

  Future<void> _stopAndAnalyze(String targetText) async {
    _timer?.cancel();
    setState(() {
      _isRecording = false;
      _isAnalyzing = true;
      _errorMessage = null;
    });

    try {
      final recordedAudio = await _recorder.stopAndRead();
      if (recordedAudio == null) {
        setState(() {
          _isAnalyzing = false;
          _errorMessage = 'Recording was empty. Please speak and try again.';
        });
        return;
      }

      final result =
          await ref.read(pronunciationRepositoryProvider).submitPronunciation(
                audio: recordedAudio,
                referenceText: targetText,
                locale: _locale,
              );

      if (mounted) {
        setState(() {
          _latestResult = result;
          _isAnalyzing = false;
        });
        ref.invalidate(speechHistoryProvider);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _errorMessage = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final promptsAsync = ref.watch(pronunciationPromptsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pronunciation Practice'),
        actions: [
          IconButton(
            tooltip: 'Assessment History',
            icon: const Icon(Icons.history_rounded),
            onPressed: () => context.push('/pronunciation/history'),
          ),
        ],
      ),
      body: promptsAsync.when(
        loading: () =>
            const AppLoadingView(message: 'Loading practice prompts...'),
        error: (err, _) => AppErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(pronunciationPromptsProvider),
        ),
        data: (prompts) {
          final hasCustom =
              widget.initialText != null && widget.initialText!.isNotEmpty;
          final currentPrompt = prompts[_selectedPromptIndex % prompts.length];
          final targetText =
              hasCustom ? widget.initialText! : currentPrompt.text;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Locale selector
              Row(
                children: [
                  const Text('Accent Locale:',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(width: 10),
                  DropdownButton<String>(
                    value: _locale,
                    items: const [
                      DropdownMenuItem(value: 'en-US', child: Text('en-US')),
                      DropdownMenuItem(value: 'en-IN', child: Text('en-IN')),
                      DropdownMenuItem(value: 'en-GB', child: Text('en-GB')),
                    ],
                    onChanged: _isRecording || _isAnalyzing
                        ? null
                        : (v) => setState(() => _locale = v ?? 'en-US'),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Prompt Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!hasCustom)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Chip(
                              label: Text(
                                '${currentPrompt.category.toUpperCase()} • ${currentPrompt.difficultyLevel.toUpperCase()}',
                              ),
                            ),
                            TextButton(
                              onPressed: _isRecording || _isAnalyzing
                                  ? null
                                  : () => setState(() {
                                        _selectedPromptIndex =
                                            (_selectedPromptIndex + 1) %
                                                prompts.length;
                                        _latestResult = null;
                                        _errorMessage = null;
                                      }),
                              child: const Text('Next Prompt'),
                            ),
                          ],
                        ),
                      const SizedBox(height: 10),
                      Text(
                        targetText,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (!hasCustom && currentPrompt.phonetic.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          currentPrompt.phonetic,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                      if (!hasCustom &&
                          currentPrompt.tamilHint.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          currentPrompt.tamilHint,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        children: [
                          AudioPlayButton(text: targetText, label: 'Listen'),
                          AudioPlayButton(
                            text: targetText,
                            slow: true,
                            label: 'Slow',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Privacy disclosure
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest
                      .withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline_rounded,
                        size: 18, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'When you record, your voice is uploaded securely to FLUENTO servers for pronunciation analysis.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Record button
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _isAnalyzing
                          ? null
                          : () => _toggleRecording(targetText),
                      child: Container(
                        width: 84,
                        height: 84,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isRecording
                              ? AppColors.error
                              : theme.colorScheme.primary,
                        ),
                        child: Icon(
                          _isRecording
                              ? Icons.stop_rounded
                              : Icons.mic_rounded,
                          color: Colors.white,
                          size: 38,
                        ),
                      ),
                    ).animate(target: _isRecording ? 1 : 0).scaleXY(
                          end: 1.08,
                          duration: 500.ms,
                        ),
                    const SizedBox(height: 10),
                    Text(
                      _isAnalyzing
                          ? 'Analyzing pronunciation...'
                          : _isRecording
                              ? 'Recording (${_secondsElapsed}s) — Tap to Stop'
                              : 'Tap microphone and repeat aloud',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              if (_isAnalyzing) ...[
                const SizedBox(height: 16),
                const Center(child: CircularProgressIndicator()),
              ],

              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    _errorMessage!,
                    style:
                        TextStyle(color: theme.colorScheme.onErrorContainer),
                  ),
                ),
              ],

              if (_latestResult != null) ...[
                const SizedBox(height: 20),
                _PronunciationResultCard(result: _latestResult!),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _PronunciationResultCard extends StatelessWidget {
  final PronunciationResult result;

  const _PronunciationResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Overall Score: ${result.overallScore.toStringAsFixed(1)}%',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: result.overallScore >= 75
                        ? AppColors.secondary
                        : AppColors.warning,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Recognized: "${result.recognizedText}"'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text('Accuracy: ${result.accuracyScore}%')),
                if (result.fluencyScore != null)
                  Chip(label: Text('Fluency: ${result.fluencyScore}%')),
                if (result.completenessScore != null)
                  Chip(
                      label:
                          Text('Completeness: ${result.completenessScore}%')),
                if (result.prosodyScore != null)
                  Chip(label: Text('Prosody: ${result.prosodyScore}%')),
              ],
            ),
            if (result.correctlyPronouncedWords.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text('Correctly Pronounced Words',
                  style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: result.correctlyPronouncedWords
                    .map((w) => Chip(
                          label: Text(w),
                          backgroundColor:
                              AppColors.secondary.withValues(alpha: 0.16),
                        ))
                    .toList(),
              ),
            ],
            if (result.difficultWords.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text('Words Needing Practice', style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: result.difficultWords
                    .map((w) => Chip(
                          label: Text(w),
                          backgroundColor:
                              AppColors.error.withValues(alpha: 0.14),
                        ))
                    .toList(),
              ),
            ],
            if (result.incorrectSounds.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text('Incorrect Sounds (Phonemes)',
                  style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              ...result.incorrectSounds.map((s) => Text('• $s')),
            ],
            if (result.suggestedCorrections.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text('Suggested Corrections', style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              ...result.suggestedCorrections.map((c) => Text('• $c')),
            ],
            if (result.practiceRecommendations.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text('Recommendations', style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              ...result.practiceRecommendations.map((r) => Text('• $r')),
            ],
            if (result.capabilityNote.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                result.capabilityNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
