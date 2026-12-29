import 'package:flutter/foundation.dart';
import 'package:record/record.dart';

import 'audio_platform_web.dart'
    if (dart.library.io) 'audio_platform_io.dart' as platform_audio;
import 'recorded_audio.dart';

class CrossPlatformAudioRecorder {
  final AudioRecorder _recorder = AudioRecorder();
  String _currentExt = 'wav';

  Future<String?> ensureMicPermissionAndStart() async {
    final nativeOk = await platform_audio.requestNativeMicPermission();
    if (!nativeOk) {
      return 'Microphone permission is required. Please allow microphone access in Settings.';
    }

    final hasPerm = await _recorder.hasPermission();
    if (!hasPerm) {
      return 'Microphone permission was not granted. Please allow microphone access and try again.';
    }

    RecordConfig config;
    if (kIsWeb) {
      final supportsOpus =
          await _recorder.isEncoderSupported(AudioEncoder.opus);
      _currentExt = supportsOpus ? 'webm' : 'wav';
      config = RecordConfig(
        encoder: supportsOpus ? AudioEncoder.opus : AudioEncoder.wav,
      );
    } else {
      final supportsWav = await _recorder.isEncoderSupported(AudioEncoder.wav);
      if (supportsWav) {
        _currentExt = 'wav';
        config = const RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
        );
      } else {
        _currentExt = 'm4a';
        config = const RecordConfig(
          encoder: AudioEncoder.aacLc,
          sampleRate: 16000,
          numChannels: 1,
        );
      }
    }

    final path = await platform_audio.buildRecordingPath(_currentExt);
    await _recorder.start(config, path: path);
    return null;
  }

  Future<RecordedAudio?> stopAndRead() async {
    final path = await _recorder.stop();
    if (path == null || path.isEmpty) return null;
    final bytes = await platform_audio.readRecordedBytes(path);
    if (bytes.isEmpty) return null;
    return RecordedAudio(
      bytes: bytes,
      filename: 'recording.$_currentExt',
    );
  }

  void dispose() {
    _recorder.dispose();
  }
}
