import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/services/cross_platform_recorder.dart';
import '../../../shared/services/pronunciation_audio_service.dart';
import '../../../shared/widgets/app_state_widgets.dart';
import '../../../shared/widgets/audio_play_button.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/ai_tutor_repository.dart';
import '../domain/ai_tutor_models.dart';

class AiTutorScreen extends ConsumerStatefulWidget {
  const AiTutorScreen({super.key});

  @override
  ConsumerState<AiTutorScreen> createState() => _AiTutorScreenState();
}

class _AiTutorScreenState extends ConsumerState<AiTutorScreen> {
  final TextEditingController _inputCtrl = TextEditingController();
  final CrossPlatformAudioRecorder _recorder = CrossPlatformAudioRecorder();

  ConversationModeInfo? _selectedMode;
  String? _sessionId;
  final List<TutorMessage> _messages = [];
  bool _sending = false;
  bool _isRecording = false;
  bool _autoSpeak = true;
  ConversationFeedback? _feedback;
  String? _error;

  @override
  void dispose() {
    _inputCtrl.dispose();
    _recorder.dispose();
    super.dispose();
  }

  void _startMode(ConversationModeInfo mode) {
    setState(() {
      _selectedMode = mode;
      _sessionId = null;
      _feedback = null;
      _error = null;
      _messages
        ..clear()
        ..add(TutorMessage(role: 'assistant', content: mode.starterPrompt));
    });
    if (_autoSpeak) {
      ref.read(pronunciationAudioProvider.notifier).speak(mode.starterPrompt);
    }
  }

  Future<void> _sendMessage(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty || _selectedMode == null) return;

    final lang = ref.read(authControllerProvider).preferredLanguage;
    final userMsg = TutorMessage(role: 'user', content: trimmed);

    setState(() {
      _messages.add(userMsg);
      _inputCtrl.clear();
      _sending = true;
      _error = null;
    });

    try {
      final res = await ref.read(aiTutorRepositoryProvider).sendTurn(
            sessionId: _sessionId,
            mode: _selectedMode!.mode,
            message: trimmed,
            history: _messages,
            preferredLanguage: lang,
          );
      if (!mounted) return;
      setState(() {
        _sessionId = res.sessionId;
        _messages.add(
          TutorMessage(
            role: 'assistant',
            content: res.reply,
            gentleTip: res.gentleTip,
            vocabularySuggestion: res.vocabularySuggestion,
            betterSentence: res.betterSentence,
          ),
        );
        _sending = false;
      });
      if (_autoSpeak && res.reply.isNotEmpty) {
        ref.read(pronunciationAudioProvider.notifier).speak(res.reply);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = e.toString();
        });
      }
    }
  }

  Future<void> _toggleVoiceInput() async {
    if (_isRecording) {
      setState(() {
        _isRecording = false;
        _sending = true;
      });
      try {
        final audio = await _recorder.stopAndRead();
        if (audio != null) {
          final transcript = await ref
              .read(aiTutorRepositoryProvider)
              .transcribeVoiceTurn(audio);
          if (transcript.trim().isNotEmpty) {
            await _sendMessage(transcript);
            return;
          } else {
            setState(() {
              _error = 'No speech detected. Please speak clearly and try again.';
            });
          }
        }
      } catch (e) {
        setState(() => _error = e.toString());
      } finally {
        if (mounted) setState(() => _sending = false);
      }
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
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = 'Unable to start voice recording ($e).';
      });
    }
  }

  Future<void> _requestFinalFeedback() async {
    if (_selectedMode == null || _messages.length < 2) return;
    final lang = ref.read(authControllerProvider).preferredLanguage;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final fb = await ref.read(aiTutorRepositoryProvider).fetchFeedback(
            sessionId: _sessionId,
            mode: _selectedMode!.mode,
            messages: _messages,
            preferredLanguage: lang,
          );
      if (mounted) {
        setState(() {
          _feedback = fb;
          _sending = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final modesAsync = ref.watch(conversationModesProvider);
    final theme = Theme.of(context);

    if (_selectedMode == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('AI English Speaking Tutor')),
        body: modesAsync.when(
          loading: () =>
              const AppLoadingView(message: 'Loading conversation modes...'),
          error: (err, _) => AppErrorView(
            message: err.toString(),
            onRetry: () => ref.invalidate(conversationModesProvider),
          ),
          data: (modes) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Choose a Practice Scenario',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              ...modes.map(
                (m) => Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                          AppColors.accent.withValues(alpha: 0.14),
                      child: const Icon(Icons.smart_toy_rounded,
                          color: AppColors.accent),
                    ),
                    title: Text(m.title,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(m.description),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _startMode(m),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_feedback != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Session Feedback'),
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => setState(() => _selectedMode = null),
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Communication Feedback',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(_feedback!.communicationFeedback),
                  ],
                ),
              ),
            ),
            if (_feedback!.grammarMistakes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Grammar Corrections',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      ..._feedback!.grammarMistakes.map(
                        (gm) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('✗ ${gm.original}',
                                  style:
                                      const TextStyle(color: AppColors.error)),
                              Text('✓ ${gm.correction}',
                                  style: const TextStyle(
                                      color: AppColors.secondary,
                                      fontWeight: FontWeight.w700)),
                              Text(gm.explanation,
                                  style: theme.textTheme.bodySmall),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            if (_feedback!.betterSentences.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Better Sentence Suggestions',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      ..._feedback!.betterSentences.map((s) => Text('• $s')),
                    ],
                  ),
                ),
              ),
            ],
            if (_feedback!.newVocabulary.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('New Vocabulary',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      ..._feedback!.newVocabulary.map((v) => Text('• $v')),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => setState(() => _selectedMode = null),
              child: const Text('Start Another Conversation'),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedMode!.title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => setState(() => _selectedMode = null),
        ),
        actions: [
          IconButton(
            tooltip: _autoSpeak ? 'Mute auto-voice' : 'Enable auto-voice',
            icon: Icon(
              _autoSpeak
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
            ),
            onPressed: () => setState(() => _autoSpeak = !_autoSpeak),
          ),
          TextButton(
            onPressed: _messages.length >= 2 && !_sending
                ? _requestFinalFeedback
                : null,
            child: const Text('Finish'),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, idx) {
                final msg = _messages[idx];
                final isUser = msg.role == 'user';
                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 320),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isUser
                          ? theme.colorScheme.primary
                          : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg.content,
                          style: TextStyle(
                            color: isUser
                                ? Colors.white
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                        if (!isUser) ...[
                          const SizedBox(height: 6),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AudioPlayButton(text: msg.content),
                            ],
                          ),
                          if (msg.gentleTip.isNotEmpty ||
                              msg.betterSentence.isNotEmpty) ...[
                            const Divider(height: 12),
                            if (msg.gentleTip.isNotEmpty)
                              Text(
                                'Tip: ${msg.gentleTip}',
                                style: theme.textTheme.bodySmall,
                              ),
                            if (msg.betterSentence.isNotEmpty)
                              Text(
                                'Try saying: "${msg.betterSentence}"',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                          ],
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Text(
                _error!,
                style: TextStyle(color: theme.colorScheme.error, fontSize: 12),
              ),
            ),
          if (_sending) const LinearProgressIndicator(minHeight: 2),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: _sending ? null : _toggleVoiceInput,
                    icon: Icon(
                      _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                      color: _isRecording ? AppColors.error : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _inputCtrl,
                      decoration: InputDecoration(
                        hintText: _isRecording
                            ? 'Recording... tap stop to send'
                            : 'Type your reply...',
                      ),
                      onSubmitted: _sending ? null : _sendMessage,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed:
                        _sending ? null : () => _sendMessage(_inputCtrl.text),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
