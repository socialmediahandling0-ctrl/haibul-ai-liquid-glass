import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../models/assistant_profile.dart';
import '../theme/haibul_theme.dart';

/// Unique animated visual emblem tailored to each assistant's identity.
class AssistantVisualEmblem extends StatefulWidget {
  const AssistantVisualEmblem({
    super.key,
    required this.profile,
    this.size = 46,
  });

  final AssistantProfile profile;
  final double size;

  @override
  State<AssistantVisualEmblem> createState() => _AssistantVisualEmblemState();
}

class _AssistantVisualEmblemState extends State<AssistantVisualEmblem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: switch (widget.profile.id) {
        AssistantId.maya => const Duration(seconds: 7),
        AssistantId.jarvis => const Duration(milliseconds: 2400),
        AssistantId.ultron => const Duration(seconds: 6),
        AssistantId.haibul => const Duration(seconds: 8),
      },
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
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final phase = _controller.value * math.pi * 2;
            return CustomPaint(
              painter: switch (widget.profile.id) {
                AssistantId.maya => _MayaConstellationPainter(
                    phase: phase,
                    primary: widget.profile.primaryColor,
                    secondary: widget.profile.secondaryColor,
                  ),
                AssistantId.jarvis => _JarvisWaveBadgePainter(
                    phase: phase,
                    primary: widget.profile.primaryColor,
                    highlight: widget.profile.highlightColor,
                  ),
                AssistantId.ultron => _UltronReactorPainter(
                    phase: phase,
                    primary: widget.profile.primaryColor,
                    secondary: widget.profile.secondaryColor,
                    highlight: widget.profile.highlightColor,
                  ),
                AssistantId.haibul => _HaibulPrismPainter(
                    phase: phase,
                    primary: widget.profile.primaryColor,
                    secondary: widget.profile.secondaryColor,
                    highlight: widget.profile.highlightColor,
                  ),
              },
            );
          },
        ),
      ),
    );
  }
}

/// MAYA AI: Elegant cyan & violet orbiting petal/constellation geometry.
class _MayaConstellationPainter extends CustomPainter {
  const _MayaConstellationPainter({
    required this.phase,
    required this.primary,
    required this.secondary,
  });

  final double phase;
  final Color primary;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide * 0.44;

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            primary.withValues(alpha: 0.34),
            secondary.withValues(alpha: 0.16),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.45;

    for (var i = 0; i < 3; i++) {
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(phase * (i.isEven ? 1 : -1) * 0.5 + i * math.pi / 3);
      stroke.color = (i.isEven ? primary : secondary).withValues(alpha: 0.84);
      canvas.drawOval(
        Rect.fromCenter(center: Offset.zero, width: r * 1.56, height: r * 0.68),
        stroke,
      );
      canvas.restore();
    }

    // Orbiting constellation nodes.
    final nodePaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 3; i++) {
      final a = phase + i * (math.pi * 2 / 3);
      final pt = Offset(c.dx + math.cos(a) * r * 0.72, c.dy + math.sin(a) * r * 0.72);
      nodePaint.color = Colors.white.withValues(alpha: 0.9);
      canvas.drawCircle(pt, 2.0, nodePaint);
    }

    canvas.drawCircle(
      c,
      r * 0.24,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.white, primary, Colors.transparent],
        ).createShader(Rect.fromCircle(center: c, radius: r * 0.24)),
    );
  }

  @override
  bool shouldRepaint(covariant _MayaConstellationPainter old) =>
      old.phase != phase;
}

/// JARVIS AI: Electric blue circular acoustic waveform core.
class _JarvisWaveBadgePainter extends CustomPainter {
  const _JarvisWaveBadgePainter({
    required this.phase,
    required this.primary,
    required this.highlight,
  });

  final double phase;
  final Color primary;
  final Color highlight;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide * 0.44;

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            primary.withValues(alpha: 0.34),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );

    // Outer HUD segmented ring.
    final hudPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..color = highlight.withValues(alpha: 0.65);
    final rect = Rect.fromCircle(center: c, radius: r * 0.88);
    for (var i = 0; i < 4; i++) {
      canvas.drawArc(rect, phase * 0.6 + i * math.pi / 2, 0.92, false, hudPaint);
    }

    // Center live equalizer bars.
    const barCount = 5;
    final barW = size.width * 0.068;
    final gap = size.width * 0.055;
    final totalW = barCount * barW + (barCount - 1) * gap;
    final startX = c.dx - totalW / 2 + barW / 2;
    final barPaint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = barW;

    for (var i = 0; i < barCount; i++) {
      final amp = 0.28 +
          0.72 * (0.5 + 0.5 * math.sin(phase * 2.0 + i * 0.95));
      final envelope = 1.0 - ((i - 2).abs() * 0.22);
      final h = r * 1.02 * amp * envelope;
      final x = startX + i * (barW + gap);
      barPaint.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.white, highlight, primary],
      ).createShader(Rect.fromLTWH(x - barW, c.dy - h / 2, barW * 2, h));
      canvas.drawLine(Offset(x, c.dy - h / 2), Offset(x, c.dy + h / 2), barPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _JarvisWaveBadgePainter old) =>
      old.phase != phase;
}

/// ULTRON AI: Crimson & obsidian futuristic hex-reactor core.
class _UltronReactorPainter extends CustomPainter {
  const _UltronReactorPainter({
    required this.phase,
    required this.primary,
    required this.secondary,
    required this.highlight,
  });

  final double phase;
  final Color primary;
  final Color secondary;
  final Color highlight;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide * 0.44;

    // Crimson ambient halo.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            primary.withValues(alpha: 0.40),
            secondary.withValues(alpha: 0.22),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );

    // Outer rotating hex chassis.
    final hex = Path();
    for (var i = 0; i < 6; i++) {
      final a = phase * 0.25 + i * math.pi / 3;
      final pt = Offset(c.dx + math.cos(a) * r * 0.88, c.dy + math.sin(a) * r * 0.88);
      if (i == 0) {
        hex.moveTo(pt.dx, pt.dy);
      } else {
        hex.lineTo(pt.dx, pt.dy);
      }
    }
    hex.close();
    canvas.drawPath(hex, Paint()..color = const Color(0xFF1A070A));
    canvas.drawPath(
      hex,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = primary.withValues(alpha: 0.85),
    );

    // Counter-rotating laser iris arcs.
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..color = highlight.withValues(alpha: 0.88);
    final irisRect = Rect.fromCircle(center: c, radius: r * 0.56);
    for (var i = 0; i < 3; i++) {
      canvas.drawArc(irisRect, -phase + i * (math.pi * 2 / 3), 0.72, false, arcPaint);
    }

    // Pulsing crimson eye slit / core.
    final pulse = 0.7 + 0.3 * math.sin(phase * 2);
    canvas.drawCircle(
      c,
      r * 0.26 * pulse,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.white, highlight, primary, Colors.transparent],
        ).createShader(Rect.fromCircle(center: c, radius: r * 0.32)),
    );
  }

  @override
  bool shouldRepaint(covariant _UltronReactorPainter old) =>
      old.phase != phase;
}

/// HAIBUL AI: Signature flagship blue & violet prism-orb core.
class _HaibulPrismPainter extends CustomPainter {
  const _HaibulPrismPainter({
    required this.phase,
    required this.primary,
    required this.secondary,
    required this.highlight,
  });

  final double phase;
  final Color primary;
  final Color secondary;
  final Color highlight;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide * 0.44;

    canvas.drawCircle(
      c,
      r * 1.05,
      Paint()
        ..shader = RadialGradient(
          colors: [
            highlight.withValues(alpha: 0.42),
            primary.withValues(alpha: 0.32),
            secondary.withValues(alpha: 0.24),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r * 1.05)),
    );

    // Sweeping crystalline gradient ring.
    final ringRect = Rect.fromCircle(center: c, radius: r * 0.84);
    canvas.drawCircle(
      c,
      r * 0.84,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.9
        ..shader = SweepGradient(
          transform: GradientRotation(phase),
          colors: [
            HaibulColors.frostWhite,
            highlight,
            primary,
            secondary,
            HaibulColors.frostWhite,
          ],
        ).createShader(ringRect),
    );

    // Inner glass diamond facet.
    final diamond = Path();
    for (var i = 0; i < 4; i++) {
      final a = phase * 0.35 + i * math.pi / 2;
      final pt = Offset(c.dx + math.cos(a) * r * 0.56, c.dy + math.sin(a) * r * 0.56);
      if (i == 0) {
        diamond.moveTo(pt.dx, pt.dy);
      } else {
        diamond.lineTo(pt.dx, pt.dy);
      }
    }
    diamond.close();
    canvas.drawPath(
      diamond,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.72),
            highlight.withValues(alpha: 0.42),
            secondary.withValues(alpha: 0.58),
          ],
        ).createShader(Rect.fromCircle(center: c, radius: r * 0.6)),
    );

    // Specular star core.
    canvas.drawCircle(
      c,
      r * 0.20,
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.white, highlight, Colors.transparent],
        ).createShader(Rect.fromCircle(center: c, radius: r * 0.24)),
    );
  }

  @override
  bool shouldRepaint(covariant _HaibulPrismPainter old) => old.phase != phase;
}
