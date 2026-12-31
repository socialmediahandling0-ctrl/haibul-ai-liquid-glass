import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/haibul_theme.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/space_background.dart';

/// Cinematic Liquid Glass startup screen featuring an animated custom HAIBUL AI
/// logo, counter-rotating orbital energy rings, pulsing shockwave ripples,
/// shimmering typography, and a unique glowing liquid progress bar that holds
/// the user smoothly inside the app until startup initialization completes.
class StartupSplashScreen extends StatefulWidget {
  const StartupSplashScreen({
    super.key,
    required this.initFuture,
    required this.onReady,
    this.minDuration = const Duration(milliseconds: 2800),
  });

  final Future<void> initFuture;
  final VoidCallback onReady;
  final Duration minDuration;

  @override
  State<StartupSplashScreen> createState() => _StartupSplashScreenState();
}

class _StartupSplashScreenState extends State<StartupSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _orbitController;
  late final AnimationController _progressController;
  late final AnimationController _exitController;

  bool _exiting = false;
  bool _initFinished = false;
  bool _minTimeFinished = false;

  static const List<String> _stages = [
    'Waking Spatial Core…',
    'Preparing Secure Storage…',
    'Loading Liquid Glass UI…',
    'Entering Your AI Universe…',
  ];

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat();

    _progressController = AnimationController(
      vsync: this,
      duration: widget.minDuration,
    );

    _exitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    widget.initFuture
        .timeout(const Duration(seconds: 5), onTimeout: () {})
        .whenComplete(() {
      if (!mounted) return;
      _initFinished = true;
      _maybeEnterApp();
    });

    _progressController.forward().whenComplete(() {
      if (!mounted) return;
      _minTimeFinished = true;
      _maybeEnterApp();
    });
  }

  void _maybeEnterApp() {
    if (_exiting || !_initFinished || !_minTimeFinished) return;
    _exiting = true;
    _exitController.forward().whenComplete(() {
      if (mounted) widget.onReady();
    });
  }

  @override
  void dispose() {
    _orbitController.dispose();
    _progressController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final logoSize = (size.shortestSide * 0.34).clamp(112.0, 152.0);
    final stageSize = logoSize * 1.95;

    return Scaffold(
      backgroundColor: HaibulColors.spaceBlack,
      body: AnimatedBuilder(
        animation: Listenable.merge([
          _orbitController,
          _progressController,
          _exitController,
        ]),
        builder: (context, _) {
          final orbit = _orbitController.value;
          final rawProgress =
              Curves.easeInOutCubic.transform(_progressController.value);
          final exitT = Curves.easeInCubic.transform(_exitController.value);
          final pulse = 0.5 + 0.5 * math.sin(orbit * math.pi * 4);
          final levitate = math.sin(orbit * math.pi * 2) * 6.0;
          final entrance =
              Curves.easeOutBack.transform((rawProgress * 2.4).clamp(0.0, 1.0));
          final stageIndex =
              (rawProgress * (_stages.length - 0.01)).floor().clamp(0, _stages.length - 1);
          final percent = (rawProgress * 100).round();

          return Opacity(
            opacity: (1.0 - exitT).clamp(0.0, 1.0),
            child: Transform.scale(
              scale: 1.0 + exitT * 0.08,
              child: SpaceBackground(
                accentTint: HaibulColors.violet,
                secondaryTint: HaibulColors.electricBlue,
                child: SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 20,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Centerpiece Animated Custom Logo with Orbital Rings
                          RepaintBoundary(
                            child: Transform.translate(
                              offset: Offset(0, levitate),
                              child: Transform.scale(
                                scale: entrance.clamp(0.65, 1.08),
                                child: SizedBox(
                                  width: stageSize,
                                  height: stageSize,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      // Deep breathing radial nebula halo
                                      Container(
                                        width: logoSize * 1.65,
                                        height: logoSize * 1.65,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: RadialGradient(
                                            colors: [
                                              HaibulColors.violet.withValues(
                                                alpha: 0.34 + pulse * 0.16,
                                              ),
                                              HaibulColors.electricBlue
                                                  .withValues(
                                                alpha: 0.22 + pulse * 0.10,
                                              ),
                                              Colors.transparent,
                                            ],
                                            stops: const [0.0, 0.48, 1.0],
                                          ),
                                        ),
                                      ),
                                      // Counter-rotating orbital rings, ripples & sparks
                                      CustomPaint(
                                        size: Size(stageSize, stageSize),
                                        painter: _SplashOrbitPainter(
                                          phase: orbit * math.pi * 2,
                                          pulse: pulse,
                                          logoRadius: logoSize / 2,
                                        ),
                                      ),
                                      // Translucent liquid glass halo collar
                                      Container(
                                        width: logoSize + 14,
                                        height: logoSize + 14,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: HaibulColors.iceBlue
                                                .withValues(
                                              alpha: 0.32 + pulse * 0.28,
                                            ),
                                            width: 1.4,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: HaibulColors.violet
                                                  .withValues(
                                                alpha: 0.48 + pulse * 0.24,
                                              ),
                                              blurRadius: 28 + pulse * 14,
                                              spreadRadius: 2,
                                            ),
                                            BoxShadow(
                                              color: HaibulColors.cyan
                                                  .withValues(
                                                alpha: 0.20 + pulse * 0.16,
                                              ),
                                              blurRadius: 18,
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Uploaded custom HAIBUL AI glowing orb logo + specular sheen
                                      ClipOval(
                                        child: SizedBox(
                                          width: logoSize,
                                          height: logoSize,
                                          child: Stack(
                                            fit: StackFit.expand,
                                            children: [
                                              Image.asset(
                                                'assets/images/haibul_logo.png',
                                                fit: BoxFit.cover,
                                                filterQuality:
                                                    FilterQuality.high,
                                                semanticLabel:
                                                    'HAIBUL AI animated logo',
                                                errorBuilder: (_, _, _) =>
                                                    const DecoratedBox(
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    gradient: RadialGradient(
                                                      colors: [
                                                        HaibulColors.violet,
                                                        HaibulColors
                                                            .electricBlue,
                                                        HaibulColors.spaceBlack,
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              // Sweeping glossy glass reflection
                                              IgnorePointer(
                                                child: Transform.translate(
                                                  offset: Offset(
                                                    ((orbit * 2.4) % 2.4 - 1.2) *
                                                        logoSize *
                                                        1.4,
                                                    0,
                                                  ),
                                                  child: Transform.rotate(
                                                    angle: -0.45,
                                                    child: Container(
                                                      width: logoSize * 0.26,
                                                      decoration: BoxDecoration(
                                                        gradient:
                                                            LinearGradient(
                                                          colors: [
                                                            Colors.transparent,
                                                            Colors.white
                                                                .withValues(
                                                              alpha: 0.36,
                                                            ),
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
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 18),

                          // Shimmering Brand Title
                          ShaderMask(
                            shaderCallback: (bounds) => LinearGradient(
                              begin: Alignment(-1.2 + orbit * 2.4, -0.4),
                              end: Alignment(0.2 + orbit * 2.4, 0.4),
                              colors: const [
                                HaibulColors.frostWhite,
                                HaibulColors.iceBlue,
                                HaibulColors.softPurple,
                                HaibulColors.frostWhite,
                              ],
                              stops: const [0.0, 0.35, 0.68, 1.0],
                            ).createShader(bounds),
                            child: const Text(
                              'HAIBUL AI',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 4.5,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'SPATIAL AI OS',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 3.4,
                              color:
                                  HaibulColors.iceBlue.withValues(alpha: 0.78),
                            ),
                          ),

                          const SizedBox(height: 36),

                          // Unique Liquid Glass Loading Capsule
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 278),
                            child: LiquidGlassContainer(
                              borderRadius: 24,
                              padding: const EdgeInsets.fromLTRB(16, 13, 16, 13),
                              accentColor: HaibulColors.cyan,
                              secondaryAccent: HaibulColors.violet,
                              surfaceAlpha: 0.095,
                              glowIntensity: 0.16,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _LiquidEnergyProgressBar(
                                    progress: rawProgress,
                                    shimmerPhase: orbit,
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: AnimatedSwitcher(
                                          duration:
                                              const Duration(milliseconds: 280),
                                          child: Text(
                                            _stages[stageIndex],
                                            key: ValueKey(stageIndex),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 11.8,
                                              fontWeight: FontWeight.w500,
                                              color: HaibulColors.mutedIce,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '$percent%',
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: HaibulColors.iceBlue,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LiquidEnergyProgressBar extends StatelessWidget {
  const _LiquidEnergyProgressBar({
    required this.progress,
    required this.shimmerPhase,
  });

  final double progress;
  final double shimmerPhase;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 7,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(99),
        color: Colors.white.withValues(alpha: 0.08),
      ),
      clipBehavior: Clip.antiAlias,
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress.clamp(0.06, 1.0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(99),
            gradient: LinearGradient(
              begin: Alignment(-1.5 + shimmerPhase * 2.0, 0),
              end: Alignment(1.5 + shimmerPhase * 2.0, 0),
              colors: const [
                HaibulColors.electricBlue,
                HaibulColors.cyan,
                HaibulColors.frostWhite,
                HaibulColors.violet,
                HaibulColors.electricBlue,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: HaibulColors.cyan.withValues(alpha: 0.65),
                blurRadius: 10,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SplashOrbitPainter extends CustomPainter {
  const _SplashOrbitPainter({
    required this.phase,
    required this.pulse,
    required this.logoRadius,
  });

  final double phase;
  final double pulse;
  final double logoRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // 1. Expanding sonar ripple waves
    for (var i = 0; i < 2; i++) {
      final t = ((phase / (math.pi * 2)) + i * 0.5) % 1.0;
      final r = logoRadius * (1.12 + t * 0.78);
      final alpha = (1.0 - t) * 0.28;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4 * (1.0 - t * 0.5)
          ..color = HaibulColors.iceBlue.withValues(alpha: alpha),
      );
    }

    // 2. Counter-rotating segmented orbital energy arcs
    final outerR = logoRadius * 1.38;
    final innerR = logoRadius * 1.24;

    final outerArcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        transform: GradientRotation(phase),
        colors: [
          Colors.transparent,
          HaibulColors.cyan.withValues(alpha: 0.85),
          Colors.white.withValues(alpha: 0.92),
          HaibulColors.violet.withValues(alpha: 0.78),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: outerR));

    for (var i = 0; i < 3; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: outerR),
        phase + i * (math.pi * 2 / 3),
        1.15,
        false,
        outerArcPaint,
      );
    }

    final innerArcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..color = HaibulColors.softPurple.withValues(alpha: 0.56 + pulse * 0.24);

    for (var i = 0; i < 2; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: innerR),
        -phase * 1.4 + i * math.pi,
        1.5,
        false,
        innerArcPaint,
      );
    }

    // 3. Tilted glass ellipse ring
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.42 + math.sin(phase) * 0.08);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: logoRadius * 3.15,
        height: logoRadius * 1.02,
      ),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15
        ..color = HaibulColors.iceBlue.withValues(alpha: 0.38 + pulse * 0.2),
    );
    canvas.restore();

    // 4. Orbiting luminous sparks
    final sparkPaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < 6; i++) {
      final speed = i.isEven ? 1.0 : -1.35;
      final angle = phase * speed + i * (math.pi / 3);
      final r = i.isEven ? outerR : logoRadius * 1.56;
      final pt = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      final color = i.isEven ? HaibulColors.cyan : HaibulColors.softPurple;
      sparkPaint.color = color.withValues(alpha: 0.36);
      canvas.drawCircle(pt, 5.2, sparkPaint);
      sparkPaint.color = Colors.white.withValues(alpha: 0.95);
      canvas.drawCircle(pt, 2.0, sparkPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SplashOrbitPainter oldDelegate) =>
      oldDelegate.phase != phase || oldDelegate.pulse != pulse;
}
