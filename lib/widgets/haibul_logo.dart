import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/haibul_theme.dart';

/// Geometric vector brand mark and typography lockup for HAIBUL AI.
class HaibulLogo extends StatelessWidget {
  const HaibulLogo({
    super.key,
    this.markSize = 32,
    this.showSubtitle = false,
  });

  final double markSize;
  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: markSize,
          height: markSize,
          child: CustomPaint(painter: _HaibulMarkPainter()),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [
                    HaibulColors.frostWhite,
                    HaibulColors.iceBlue,
                    HaibulColors.softPurple,
                  ],
                  stops: [0.0, 0.58, 1.0],
                ).createShader(bounds),
                child: const Text(
                  'HAIBUL AI',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.0,
                    color: Colors.white,
                    height: 1.0,
                  ),
                ),
              ),
              if (showSubtitle) ...[
                const SizedBox(height: 3),
                Text(
                  'SPATIAL AI OS',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.8,
                    color: HaibulColors.iceBlue.withValues(alpha: 0.68),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HaibulMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.shortestSide * 0.44;

    // Outer ambient bloom.
    final bloom = Paint()
      ..shader = RadialGradient(
        colors: [
          HaibulColors.electricBlue.withValues(alpha: 0.5),
          HaibulColors.violet.withValues(alpha: 0.22),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: r * 1.45));
    canvas.drawCircle(center, r * 1.45, bloom);

    // Translucent glass hexagonal prism outline.
    final hex = Path();
    for (var i = 0; i < 6; i++) {
      final angle = (math.pi / 3) * i - math.pi / 2;
      final pt = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        hex.moveTo(pt.dx, pt.dy);
      } else {
        hex.lineTo(pt.dx, pt.dy);
      }
    }
    hex.close();

    final hexFill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          HaibulColors.iceBlue.withValues(alpha: 0.32),
          HaibulColors.electricBlue.withValues(alpha: 0.16),
          HaibulColors.violet.withValues(alpha: 0.28),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(hex, hexFill);

    final hexStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white,
          HaibulColors.iceBlue,
          HaibulColors.violet,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(hex, hexStroke);

    // Inner glowing orbital ring.
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.55);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = HaibulColors.iceBlue.withValues(alpha: 0.9);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: r * 1.45, height: r * 0.56),
      ringPaint,
    );
    canvas.restore();

    // Central luminous core dot.
    final corePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white,
          HaibulColors.iceBlue,
          HaibulColors.electricBlue.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: r * 0.45));
    canvas.drawCircle(center, r * 0.45, corePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
