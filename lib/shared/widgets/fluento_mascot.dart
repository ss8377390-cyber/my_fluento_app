import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Original friendly mascot for FLUENTO ("Lumi" the Voice-Spark).
/// Uses custom vector painting — original character, no third-party branding.
class FluentoMascot extends StatelessWidget {
  final double size;
  final String? message;
  final bool happy;

  const FluentoMascot({
    super.key,
    this.size = 96,
    this.message,
    this.happy = true,
  });

  @override
  Widget build(BuildContext context) {
    final mascot = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _LumiMascotPainter(happy: happy),
      ),
    );

    if (message == null || message!.isEmpty) {
      return mascot;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            message!,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
          ),
        ),
        const SizedBox(height: 10),
        mascot,
      ],
    );
  }
}

class _LumiMascotPainter extends CustomPainter {
  final bool happy;

  _LumiMascotPainter({required this.happy});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h * 0.54);
    final radius = w * 0.38;

    // Soft outer glow
    final glowPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 1.18, glowPaint);

    // Main speech-bubble body
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.primary, AppColors.accent],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, bodyPaint);

    // Speech tail at bottom-left
    final tailPath = Path()
      ..moveTo(center.dx - radius * 0.55, center.dy + radius * 0.65)
      ..lineTo(center.dx - radius * 0.85, center.dy + radius * 1.02)
      ..lineTo(center.dx - radius * 0.15, center.dy + radius * 0.88)
      ..close();
    canvas.drawPath(tailPath, bodyPaint);

    // Top emerald spark crest
    final sparkPaint = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.fill;
    final sparkPath = Path()
      ..moveTo(center.dx, center.dy - radius * 1.28)
      ..lineTo(center.dx + radius * 0.16, center.dy - radius * 0.92)
      ..lineTo(center.dx, center.dy - radius * 0.78)
      ..lineTo(center.dx - radius * 0.16, center.dy - radius * 0.92)
      ..close();
    canvas.drawPath(sparkPath, sparkPaint);

    // Expressive eyes
    final eyeWhite = Paint()..color = Colors.white;
    final pupil = Paint()..color = const Color(0xFF0F172A);
    final leftEye = Offset(center.dx - radius * 0.32, center.dy - radius * 0.1);
    final rightEye = Offset(center.dx + radius * 0.32, center.dy - radius * 0.1);

    canvas.drawCircle(leftEye, radius * 0.18, eyeWhite);
    canvas.drawCircle(rightEye, radius * 0.18, eyeWhite);
    canvas.drawCircle(
      leftEye.translate(radius * 0.03, 0),
      radius * 0.09,
      pupil,
    );
    canvas.drawCircle(
      rightEye.translate(radius * 0.03, 0),
      radius * 0.09,
      pupil,
    );

    // Smile
    final smilePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.04
      ..strokeCap = StrokeCap.round;

    final smileRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy + radius * 0.22),
      width: radius * 0.56,
      height: radius * (happy ? 0.38 : 0.18),
    );
    canvas.drawArc(smileRect, 0.15, 2.84, false, smilePaint);
  }

  @override
  bool shouldRepaint(covariant _LumiMascotPainter oldDelegate) =>
      oldDelegate.happy != happy;
}
