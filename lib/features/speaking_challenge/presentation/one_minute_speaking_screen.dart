import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/services/cross_platform_recorder.dart';
import '../../../shared/widgets/app_state_widgets.dart';
import '../../ai_tutor/data/ai_tutor_repository.dart';
import '../../ai_tutor/domain/ai_tutor_models.dart';
import '../../auth/presentation/auth_controller.dart';

class OneMinuteSpeakingScreen extends ConsumerStatefulWidget {
  const OneMinuteSpeakingScreen({super.key});

  @override
  ConsumerState<OneMinuteSpeakingScreen> createState() =>
      _OneMinuteSpeakingScreenState();
}

class _OneMinuteSpeakingScreenState
    extends ConsumerState<OneMinuteSpeakingScreen> {
  final CrossPlatformAudioRecorder _recorder = CrossPlatformAudioRecorder();
  int _topicIndex = 0;
  bool _isRecording = false;
  bool _isSubmitting = false;
  int _secondsRemaining = 60;
  Timer? _timer;
  OneMinuteAnalysis? _latestResult;
  String? _error;

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  void _randomizeTopic(int total) {
    if (total <= 1) return;
    setState(() {
      _topicIndex = Random().nextInt(total);
      _latestResult = null;
      _error = null;
    });
  }

  Future<void> _toggleRecording(String topicTitle) async {
    if (_isRecording) {
      await _stopAndSubmit(topicTitle);
      return;
    }

    try {
      final permError = await _recorder.ensureMicPermissionAndStart();
      if (permError != null) {
        setState(() => _error = permError);
        return;
      }

      setState(() {
        _isRecording = true;
        _secondsRemaining = 60;
        _latestResult = null;
        _error = null;
      });

      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        if (_secondsRemaining <= 1) {
          _stopAndSubmit(topicTitle);
        } else {
          setState(() => _secondsRemaining--);
        }
      });
    } catch (e) {
      setState(() {
        _error = 'Unable to start audio recording ($e).';
      });
    }
  }

  Future<void> _stopAndSubmit(String topicTitle) async {
    _timer?.cancel();
    final duration = (60 - _secondsRemaining).clamp(5, 60);
    setState(() {
      _isRecording = false;
      _isSubmitting = true;
      _error = null;
    });

    try {
      final audio = await _recorder.stopAndRead();
      if (audio == null) {
        setState(() {
          _isSubmitting = false;
          _error = 'Recording was empty. Please speak and try again.';
        });
        return;
      }
      final lang = ref.read(authControllerProvider).preferredLanguage;
      final res =
          await ref.read(aiTutorRepositoryProvider).submitOneMinuteSpeech(
                audio: audio,
                topic: topicTitle,
                durationSeconds: duration,
                preferredLanguage: lang,
              );
      if (mounted) {
        setState(() {
          _latestResult = res;
          _isSubmitting = false;
        });
        ref.invalidate(oneMinuteHistoryProvider);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final topicsAsync = ref.watch(oneMinuteTopicsProvider);
    final historyAsync = ref.watch(oneMinuteHistoryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('One-Minute Speaking')),
      body: topicsAsync.when(
        loading: () => const AppLoadingView(message: 'Loading speaking topics...'),
        error: (err, _) => AppErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(oneMinuteTopicsProvider),
        ),
        data: (topics) {
          final topic = topics[_topicIndex % topics.length];
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Chip(label: const Text('TOPIC')),
                          TextButton.icon(
                            onPressed: _isRecording || _isSubmitting
                                ? null
                                : () => _randomizeTopic(topics.length),
                            icon: const Icon(Icons.shuffle_rounded),
                            label: const Text('Random Topic'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        topic.title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        topic.promptHint,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Center(
                child: Column(
                  children: [
                    Text(
                      '00:${_secondsRemaining.toString().padLeft(2, '0')}',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: _isRecording
                            ? AppColors.error
                            : theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    FloatingActionButton.large(
                      onPressed: _isSubmitting
                          ? null
                          : () => _toggleRecording(topic.title),
                      backgroundColor: _isRecording
                          ? AppColors.error
                          : theme.colorScheme.primary,
                      foregroundColor: Colors.white,
                      child: Icon(
                        _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _isSubmitting
                          ? 'Transcribing & analyzing your speech...'
                          : _isRecording
                              ? 'Speak naturally — tap stop when finished'
                              : 'Tap to start 1-minute speech',
                    ),
                  ],
                ),
              ),
              if (_isSubmitting) ...[
                const SizedBox(height: 16),
                const LinearProgressIndicator(),
              ],
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              ],
              if (_latestResult != null) ...[
                const SizedBox(height: 20),
                _OneMinuteReportCard(analysis: _latestResult!),
              ],
              const SizedBox(height: 24),
              Text('Previous Attempts',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              historyAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (items) => items.isEmpty
                    ? const Text('Your past 1-minute speeches will appear here.')
                    : Column(
                        children: items
                            .map(
                              (item) => Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  title: Text(item.topic,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  subtitle: Text(
                                    '${item.wordCount} words • ${item.wordsPerMinute} WPM',
                                  ),
                                  trailing: item.pronunciationScore != null
                                      ? Text('${item.pronunciationScore}%')
                                      : null,
                                ),
                              ),
                            )
                            .toList(),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OneMinuteReportCard extends StatelessWidget {
  final OneMinuteAnalysis analysis;

  const _OneMinuteReportCard({required this.analysis});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Speech Analysis',
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                Chip(label: Text('Words: ${analysis.wordCount}')),
                Chip(label: Text('Pace: ${analysis.wordsPerMinute} WPM')),
                if (analysis.pronunciationScore != null)
                  Chip(
                      label: Text(
                          'Pronunciation: ${analysis.pronunciationScore}%')),
              ],
            ),
            const SizedBox(height: 12),
            Text('Transcript', style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(analysis.transcript),
            const SizedBox(height: 12),
            Text('Feedback', style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(analysis.personalizedFeedback),
            if (analysis.betterExpressions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Better Expressions', style: theme.textTheme.titleSmall),
              ...analysis.betterExpressions.map((e) => Text('• $e')),
            ],
            if (analysis.grammarMistakes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Grammar Tips', style: theme.textTheme.titleSmall),
              ...analysis.grammarMistakes.map(
                (gm) => Text('• "${gm.original}" → "${gm.correction}"'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
