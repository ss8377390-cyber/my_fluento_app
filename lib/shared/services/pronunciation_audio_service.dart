import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';

class AudioPlaybackState {
  final bool isPlaying;
  final String? activeText;
  final bool isSlow;

  const AudioPlaybackState({
    this.isPlaying = false,
    this.activeText,
    this.isSlow = false,
  });
}

class PronunciationAudioController extends StateNotifier<AudioPlaybackState> {
  final FlutterTts _tts = FlutterTts();
  final AudioPlayer _player = AudioPlayer();

  PronunciationAudioController() : super(const AudioPlaybackState()) {
    _initTts();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('en-US');
    await _tts.setPitch(1.0);
    _tts.setCompletionHandler(() {
      if (mounted) state = const AudioPlaybackState();
    });
    _tts.setCancelHandler(() {
      if (mounted) state = const AudioPlaybackState();
    });
    _tts.setErrorHandler((_) {
      if (mounted) state = const AudioPlaybackState();
    });
  }

  Future<void> speak(
    String text, {
    String? audioUrl,
    bool slow = false,
  }) async {
    await stop();
    state = AudioPlaybackState(
      isPlaying: true,
      activeText: text,
      isSlow: slow,
    );

    if (audioUrl != null && audioUrl.isNotEmpty) {
      try {
        await _player.setUrl(audioUrl);
        await _player.setSpeed(slow ? 0.72 : 1.0);
        await _player.play();
        if (mounted) state = const AudioPlaybackState();
        return;
      } catch (_) {
        // Fall through to device TTS if remote audio URL fails
      }
    }

    await _tts.setSpeechRate(slow ? 0.34 : 0.48);
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _player.stop();
    await _tts.stop();
    if (mounted) state = const AudioPlaybackState();
  }

  @override
  void dispose() {
    _player.dispose();
    _tts.stop();
    super.dispose();
  }
}

final pronunciationAudioProvider = StateNotifierProvider<
    PronunciationAudioController, AudioPlaybackState>((ref) {
  return PronunciationAudioController();
});
