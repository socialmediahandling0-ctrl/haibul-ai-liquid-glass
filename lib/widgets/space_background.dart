import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/haibul_theme.dart';

/// Deep-space nebula backdrop with subtle floating light dust and scroll/pointer parallax.
class SpaceBackground extends StatefulWidget {
  const SpaceBackground({
    super.key,
    required this.child,
    this.accentTint = HaibulColors.electricBlue,
    this.secondaryTint = HaibulColors.violet,
    this.parallaxOffset = 0,
  });

  final Widget child;
  final Color accentTint;
  final Color secondaryTint;
  final double parallaxOffset;

  @override
  State<SpaceBackground> createState() => _SpaceBackgroundState();
}

class _SpaceBackgroundState extends State<SpaceBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 26),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = HaibulScope.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: HaibulColors.spaceBlack),
        Positioned.fill(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: _SpaceNebulaPainter(
                    phase: _controller.value * math.pi * 2,
                    accentTint: widget.accentTint,
                    secondaryTint: widget.secondaryTint,
                    parallaxOffset: widget.parallaxOffset,
                    performanceMode: state.performanceMode,
                    showGlow: state.ambientGlow,
                  ),
                );
              },
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _SpaceNebulaPainter extends CustomPainter {
  const _SpaceNebulaPainter({
    required this.phase,
    required this.accentTint,
    required this.secondaryTint,
    required this.parallaxOffset,
    required this.performanceMode,
    required this.showGlow,
  });

  final double phase;
  final Color accentTint;
  final Color secondaryTint;
  final double parallaxOffset;
  final bool performanceMode;
  final bool showGlow;

  static final List<_StarSeed> _stars = _generateStars();

  static List<_StarSeed> _generateStars() {
    final rng = math.Random(42);
    return List.generate(52, (i) {
      return _StarSeed(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        radius: 0.55 + rng.nextDouble() * 1.45,
        speed: 0.4 + rng.nextDouble() * 1.2,
        twinkleOffset: rng.nextDouble() * math.pi * 2,
        tinted: i % 4 == 0,
      );
    });
  }

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // Deep vertical space wash.
    final basePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF040814),
          Color(0xFF070D21),
          Color(0xFF03050C),
        ],
      ).createShader(rect);
    canvas.drawRect(rect, basePaint);

    final shiftY = (parallaxOffset * 0.14).clamp(-60.0, 60.0);

    if (showGlow) {
      // Top-left atmospheric aurora orb.
      final orb1Center = Offset(
        size.width * (0.18 + 0.05 * math.sin(phase)),
        size.height * (0.14 + 0.03 * math.cos(phase)) - shiftY * 0.5,
      );
      _drawNebula(
        canvas,
        orb1Center,
        size.longestSide * 0.56,
        accentTint.withValues(alpha: performanceMode ? 0.10 : 0.17),
      );

      // Right-center violet nebula halo.
      final orb2Center = Offset(
        size.width * (0.86 + 0.04 * math.cos(phase * 0.85)),
        size.height * (0.34 + 0.04 * math.sin(phase * 0.7)) - shiftY * 0.8,
      );
      _drawNebula(
        canvas,
        orb2Center,
        size.longestSide * 0.52,
        secondaryTint.withValues(alpha: performanceMode ? 0.09 : 0.16),
      );

      // Bottom subtle midnight cyan glow behind floating nav bar.
      final orb3Center = Offset(
        size.width * (0.5 + 0.06 * math.sin(phase * 0.5)),
        size.height * 0.90 - shiftY * 0.3,
      );
      _drawNebula(
        canvas,
        orb3Center,
        size.longestSide * 0.44,
        HaibulColors.cyan.withValues(alpha: performanceMode ? 0.05 : 0.10),
      );
    }

    // Subtle spatial depth horizon arcs (very faint geometric atmosphere).
    final gridPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = HaibulColors.iceBlue.withValues(alpha: 0.035);
    final arcCenter = Offset(size.width / 2, size.height * 0.30 - shiftY * 0.4);
    final maxArc = size.width * 0.82;
    canvas.drawCircle(arcCenter, maxArc * 0.56, gridPaint);
    canvas.drawCircle(arcCenter, maxArc * 0.82, gridPaint);

    // Subtle drifting star/dust specks.
    final count = performanceMode ? 22 : _stars.length;
    final starPaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < count; i++) {
      final s = _stars[i];
      final dx = (s.x * size.width + math.sin(phase * s.speed + s.twinkleOffset) * 8) %
          size.width;
      final rawY = (s.y * size.height +
              math.cos(phase * s.speed * 0.7 + s.twinkleOffset) * 10 -
              shiftY * (0.2 + s.radius * 0.15)) %
          size.height;
      final dy = rawY < 0 ? rawY + size.height : rawY;
      final twinkle = 0.22 + 0.52 * (0.5 + 0.5 * math.sin(phase * 2.2 + s.twinkleOffset));
      starPaint.color = (s.tinted ? HaibulColors.iceBlue : HaibulColors.frostWhite)
          .withValues(alpha: twinkle * 0.65);
      canvas.drawCircle(Offset(dx, dy), s.radius, starPaint);
    }
  }

  void _drawNebula(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color,
          color.withValues(alpha: color.a * 0.35),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _SpaceNebulaPainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.accentTint != accentTint ||
        oldDelegate.secondaryTint != secondaryTint ||
        oldDelegate.parallaxOffset != parallaxOffset ||
        oldDelegate.performanceMode != performanceMode ||
        oldDelegate.showGlow != showGlow;
  }
}

class _StarSeed {
  const _StarSeed({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.twinkleOffset,
    required this.tinted,
  });

  final double x;
  final double y;
  final double radius;
  final double speed;
  final double twinkleOffset;
  final bool tinted;
}
