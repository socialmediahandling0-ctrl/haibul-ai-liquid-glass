import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/haibul_theme.dart';

/// Official HAIBUL AI animated brand mark (custom uploaded glowing orb logo)
/// with a rotating cyan/violet energy ring, breathing halo, diagonal light
/// sheen, and tactile tap bounce.
class HaibulLogo extends StatefulWidget {
  const HaibulLogo({
    super.key,
    this.markSize = 34,
    this.showSubtitle = false,
    this.onTap,
  });

  final double markSize;
  final bool showSubtitle;
  final VoidCallback? onTap;

  @override
  State<HaibulLogo> createState() => _HaibulLogoState();
}

class _HaibulLogoState extends State<HaibulLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _pressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final t = _controller.value;
              final pulse = 0.5 + 0.5 * math.sin(t * math.pi * 2);
              final scale = (_pressed ? 0.90 : 1.0) * (1.0 + pulse * 0.045);

              return Transform.scale(
                scale: scale,
                child: SizedBox(
                  width: widget.markSize + 6,
                  height: widget.markSize + 6,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Soft breathing ambient glow
                      Container(
                        width: widget.markSize,
                        height: widget.markSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: HaibulColors.violet
                                  .withValues(alpha: 0.34 + pulse * 0.28),
                              blurRadius: 10 + pulse * 8,
                              spreadRadius: pulse * 1.2,
                            ),
                            BoxShadow(
                              color: HaibulColors.cyan
                                  .withValues(alpha: 0.16 + pulse * 0.18),
                              blurRadius: 8 + pulse * 4,
                            ),
                          ],
                        ),
                      ),
                      // Rotating luminous gradient ring
                      CustomPaint(
                        size: Size(widget.markSize + 5, widget.markSize + 5),
                        painter: _LogoRingPainter(angle: t * math.pi * 2),
                      ),
                      // Custom orb logo with subtle sweeping sheen
                      ClipOval(
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            child!,
                            IgnorePointer(
                              child: Transform.translate(
                                offset: Offset(
                                  (t * 2.6 - 1.3) * widget.markSize * 1.3,
                                  0,
                                ),
                                child: Transform.rotate(
                                  angle: -0.45,
                                  child: Container(
                                    width: widget.markSize * 0.28,
                                    height: widget.markSize * 1.5,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.transparent,
                                          Colors.white.withValues(alpha: 0.34),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
            child: Image.asset(
              'assets/images/haibul_logo.png',
              width: widget.markSize,
              height: widget.markSize,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
              semanticLabel: 'HAIBUL AI logo',
              errorBuilder: (context, error, stackTrace) => DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      HaibulColors.violet,
                      HaibulColors.electricBlue.withValues(alpha: 0.7),
                      HaibulColors.spaceBlack,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 9),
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
              if (widget.showSubtitle) ...[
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

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: row,
    );
  }
}

class _LogoRingPainter extends CustomPainter {
  const _LogoRingPainter({required this.angle});

  final double angle;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = size.shortestSide / 2 - 1;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..shader = SweepGradient(
        transform: GradientRotation(angle),
        colors: [
          Colors.white.withValues(alpha: 0.85),
          HaibulColors.cyan.withValues(alpha: 0.72),
          HaibulColors.electricBlue.withValues(alpha: 0.35),
          HaibulColors.violet.withValues(alpha: 0.88),
          Colors.white.withValues(alpha: 0.85),
        ],
      ).createShader(rect);

    canvas.drawCircle(rect.center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _LogoRingPainter oldDelegate) =>
      oldDelegate.angle != angle;
}
