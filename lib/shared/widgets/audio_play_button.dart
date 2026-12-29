import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/pronunciation_audio_service.dart';

class AudioPlayButton extends ConsumerWidget {
  final String text;
  final String? audioUrl;
  final bool slow;
  final String? label;

  const AudioPlayButton({
    super.key,
    required this.text,
    this.audioUrl,
    this.slow = false,
    this.label,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playback = ref.watch(pronunciationAudioProvider);
    final isCurrentPlaying =
        playback.isPlaying &&
        playback.activeText == text &&
        playback.isSlow == slow;

    final theme = Theme.of(context);
    final icon = isCurrentPlaying
        ? Icons.graphic_eq_rounded
        : (slow ? Icons.slow_motion_video_rounded : Icons.volume_up_rounded);

    final buttonWidget = label != null
        ? FilledButton.tonalIcon(
            onPressed: () {
              final notifier = ref.read(pronunciationAudioProvider.notifier);
              if (isCurrentPlaying) {
                notifier.stop();
              } else {
                notifier.speak(text, audioUrl: audioUrl, slow: slow);
              }
            },
            icon: Icon(icon),
            label: Text(label!),
          )
        : IconButton.filledTonal(
            tooltip: slow ? 'Listen slowly' : 'Listen pronunciation',
            onPressed: () {
              final notifier = ref.read(pronunciationAudioProvider.notifier);
              if (isCurrentPlaying) {
                notifier.stop();
              } else {
                notifier.speak(text, audioUrl: audioUrl, slow: slow);
              }
            },
            icon: Icon(
              icon,
              color: isCurrentPlaying ? theme.colorScheme.primary : null,
            ),
          );

    if (isCurrentPlaying) {
      return buttonWidget
          .animate(onPlay: (c) => c.repeat(reverse: true))
          .scaleXY(end: 1.06, duration: 400.ms);
    }
    return buttonWidget;
  }
}
