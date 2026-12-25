import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/haibul_theme.dart';

/// Smooth animated acoustic waveform bars used in voice controls and JARVIS AI card.
class VoiceWaveform extends StatefulWidget {
  const VoiceWaveform({
    super.key,
    this.active = true,
    this.barCount = 24,
    this.height = 28,
    this.primaryColor = HaibulColors.cyan,
    this.secondaryColor = HaibulColors.violet,
    this.barWidth = 3.0,
    this.spacing = 3.0,
  });

  final bool active;
  final int barCount;
  final double height;
  final Color primaryColor;
  final Color secondaryColor;
  final double barWidth;
  final double spacing;

  @override
  State<VoiceWaveform> createState() => _VoiceWaveformState();
}

class _VoiceWaveformState extends State<VoiceWaveform>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        height: widget.height,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              size: Size(
                widget.barCount * widget.barWidth +
                    (widget.barCount - 1) * widget.spacing,
                widget.height,
              ),
              painter: _WaveformPainter(
                phase: _controller.value * math.pi * 2,
                active: widget.active,
                barCount: widget.barCount,
                primaryColor: widget.primaryColor,
                secondaryColor: widget.secondaryColor,
                barWidth: widget.barWidth,
                spacing: widget.spacing,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  const _WaveformPainter({
    required this.phase,
    required this.active,
    required this.barCount,
    required this.primaryColor,
    required this.secondaryColor,
    required this.barWidth,
    required this.spacing,
  });

  final double phase;
  final bool active;
  final int barCount;
  final Color primaryColor;
  final Color secondaryColor;
  final double barWidth;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final totalW = barCount * barWidth + (barCount - 1) * spacing;
    final startX = (size.width - totalW) / 2 + barWidth / 2;
    final centerY = size.height / 2;
    final maxH = size.height * 0.92;

    final paint = Paint()
      ..strokeWidth = barWidth
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < barCount; i++) {
      final norm = barCount == 1 ? 0.5 : i / (barCount - 1);
      final envelope = math.sin(norm * math.pi);
      final waveA = 0.5 + 0.5 * math.sin(phase * 1.5 + i * 0.58);
      final waveB = 0.5 + 0.5 * math.cos(phase * 1.0 - i * 0.42);
      final combined = active ? (waveA * 0.65 + waveB * 0.35) : 0.14;
      final h = math.max(3.5, maxH * envelope * (0.20 + combined * 0.80));

      final x = startX + i * (barWidth + spacing);
      final barColor = Color.lerp(primaryColor, secondaryColor, norm)!;
      paint.color = barColor.withValues(alpha: active ? 0.88 : 0.36);

      canvas.drawLine(
        Offset(x, centerY - h / 2),
        Offset(x, centerY + h / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.active != active ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor;
  }
}
