import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../models/orb_state.dart';
import '../theme/haibul_theme.dart';

/// Giant pseudo-3D Liquid Glass AI Orb rendered natively with Flutter
/// CustomPainter, layered gradients, 3D-projected orbital glass rings,
/// depth-sorted energy particles, and state-reactive motion.
class AiOrb extends StatefulWidget {
  const AiOrb({
    super.key,
    required this.size,
    required this.state,
    this.onTap,
    this.primaryColor = HaibulColors.electricBlue,
    this.secondaryColor = HaibulColors.violet,
    this.highlightColor = HaibulColors.iceBlue,
    this.performanceMode = false,
    this.showShadowPedestal = true,
  });

  final double size;
  final OrbState state;
  final VoidCallback? onTap;
  final Color primaryColor;
  final Color secondaryColor;
  final Color highlightColor;
  final bool performanceMode;
  final bool showShadowPedestal;

  @override
  State<AiOrb> createState() => _AiOrbState();
}

class _AiOrbState extends State<AiOrb> with TickerProviderStateMixin {
  late final AnimationController _rotationController;
  late final AnimationController _pulseController;
  late final AnimationController _tapController;

  double _phaseAccumulator = 0;
  DateTime _lastTick = DateTime.now();

  @override
  void initState() {
    super.initState();
    _lastTick = DateTime.now();

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )
      ..addListener(_advancePhase)
      ..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);

    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 780),
    );
  }

  void _advancePhase() {
    final now = DateTime.now();
    final dt = (now.difference(_lastTick).inMicroseconds / 1000000.0)
        .clamp(0.0, 0.05);
    _lastTick = now;

    final speedMultiplier = switch (widget.state) {
      OrbState.idle => 0.42,
      OrbState.listening => 0.78,
      OrbState.thinking => 1.55,
    };
    _phaseAccumulator = (_phaseAccumulator + dt * speedMultiplier) % 1000.0;
  }

  void _handleTap() {
    _tapController.forward(from: 0.0);
    widget.onTap?.call();
  }

  @override
  void dispose() {
    _rotationController.removeListener(_advancePhase);
    _rotationController.dispose();
    _pulseController.dispose();
    _tapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final merged = Listenable.merge([
      _rotationController,
      _pulseController,
      _tapController,
    ]);

    return Semantics(
      label: 'HAIBUL AI Orb, state ${widget.state.label}. Tap to change state.',
      button: widget.onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap == null ? null : _handleTap,
        child: RepaintBoundary(
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: AnimatedBuilder(
              animation: merged,
              builder: (context, _) {
                final floatOffset =
                    math.sin(_phaseAccumulator * 1.9) * (widget.size * 0.024);
                final tapWave = Curves.easeOutCubic.transform(_tapController.value);
                final tapBounce = _tapController.isAnimating
                    ? 1.0 +
                        math.sin(_tapController.value * math.pi * 2) *
                            0.055 *
                            (1.0 - _tapController.value)
                    : 1.0;

                return Transform.translate(
                  offset: Offset(0, floatOffset),
                  child: Transform.scale(
                    scale: tapBounce,
                    child: CustomPaint(
                      painter: _AiOrbPainter(
                        time: _phaseAccumulator,
                        pulse: Curves.easeInOutSine
                            .transform(_pulseController.value),
                        tapRipple: _tapController.isAnimating ? tapWave : -1.0,
                        orbState: widget.state,
                        primaryColor: widget.primaryColor,
                        secondaryColor: widget.secondaryColor,
                        highlightColor: widget.highlightColor,
                        performanceMode: widget.performanceMode,
                        showShadowPedestal: widget.showShadowPedestal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _RingConfig {
  const _RingConfig({
    required this.radiusScale,
    required this.tiltX,
    required this.tiltZ,
    required this.spinSpeed,
    required this.strokeWidth,
    required this.primary,
    required this.hasComet,
    required this.isDouble,
  });

  final double radiusScale;
  final double tiltX;
  final double tiltZ;
  final double spinSpeed;
  final double strokeWidth;
  final bool primary;
  final bool hasComet;
  final bool isDouble;
}

class _OrbParticle {
  const _OrbParticle({
    required this.orbitRadius,
    required this.tiltX,
    required this.tiltZ,
    required this.angleOffset,
    required this.speed,
    required this.size,
    required this.isSecondary,
  });

  final double orbitRadius;
  final double tiltX;
  final double tiltZ;
  final double angleOffset;
  final double speed;
  final double size;
  final bool isSecondary;
}

class _AiOrbPainter extends CustomPainter {
  const _AiOrbPainter({
    required this.time,
    required this.pulse,
    required this.tapRipple,
    required this.orbState,
    required this.primaryColor,
    required this.secondaryColor,
    required this.highlightColor,
    required this.performanceMode,
    required this.showShadowPedestal,
  });

  final double time;
  final double pulse;
  final double tapRipple;
  final OrbState orbState;
  final Color primaryColor;
  final Color secondaryColor;
  final Color highlightColor;
  final bool performanceMode;
  final bool showShadowPedestal;

  static const List<_RingConfig> _rings = [
    _RingConfig(
      radiusScale: 1.26,
      tiltX: 1.18,
      tiltZ: -0.34,
      spinSpeed: 0.9,
      strokeWidth: 2.2,
      primary: true,
      hasComet: true,
      isDouble: true,
    ),
    _RingConfig(
      radiusScale: 1.40,
      tiltX: 1.32,
      tiltZ: 0.42,
      spinSpeed: -0.68,
      strokeWidth: 1.8,
      primary: false,
      hasComet: true,
      isDouble: false,
    ),
    _RingConfig(
      radiusScale: 1.54,
      tiltX: 0.96,
      tiltZ: -0.92,
      spinSpeed: 0.52,
      strokeWidth: 1.3,
      primary: true,
      hasComet: false,
      isDouble: false,
    ),
    _RingConfig(
      radiusScale: 1.14,
      tiltX: 1.42,
      tiltZ: 0.14,
      spinSpeed: -1.25,
      strokeWidth: 1.5,
      primary: false,
      hasComet: true,
      isDouble: false,
    ),
  ];

  static final List<_OrbParticle> _particles = _buildParticles();

  static List<_OrbParticle> _buildParticles() {
    final rng = math.Random(108);
    return List.generate(26, (i) {
      return _OrbParticle(
        orbitRadius: 1.18 + rng.nextDouble() * 0.46,
        tiltX: 0.55 + rng.nextDouble() * 0.95,
        tiltZ: (rng.nextDouble() - 0.5) * 2.2,
        angleOffset: rng.nextDouble() * math.pi * 2,
        speed: (i.isEven ? 1 : -1) * (0.55 + rng.nextDouble() * 0.95),
        size: 1.3 + rng.nextDouble() * 2.3,
        isSecondary: i % 3 == 0,
      );
    });
  }

  Color get _stateGlow => switch (orbState) {
        OrbState.idle => primaryColor,
        OrbState.listening => HaibulColors.cyan,
        OrbState.thinking => secondaryColor,
      };

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final coreR = size.shortestSide * (0.285 + pulse * 0.014);

    // 1. Floating spatial reflection pedestal underneath the orb.
    if (showShadowPedestal) {
      _drawPedestal(canvas, center, coreR);
    }

    // 2. Wide cinematic volumetric aura halo.
    _drawOuterHalo(canvas, center, coreR);

    // 3. Acoustic concentric ripples in Listening state.
    if (orbState == OrbState.listening) {
      _drawListeningRipples(canvas, center, coreR);
    }

    // 4. Interactive tap shockwave ripple.
    if (tapRipple >= 0 && tapRipple <= 1) {
      _drawTapRipple(canvas, center, coreR);
    }

    // 5. Back halves of 3D-projected glass rings & particles.
    _drawProjectedParticles(canvas, center, coreR, frontHalf: false);
    _drawProjectedRings(canvas, center, coreR, frontHalf: false);

    // 6. Central translucent liquid glass sphere core.
    _drawSphereCore(canvas, center, coreR);

    // 7. Front halves of 3D-projected glass rings & particles.
    _drawProjectedRings(canvas, center, coreR, frontHalf: true);
    _drawProjectedParticles(canvas, center, coreR, frontHalf: true);
  }

  void _drawPedestal(Canvas canvas, Offset center, double coreR) {
    final pedestalCenter = Offset(center.dx, center.dy + coreR * 1.48);
    final rx = coreR * (1.05 + pulse * 0.08);
    final ry = coreR * 0.22;
    final rect = Rect.fromCenter(
      center: pedestalCenter,
      width: rx * 2,
      height: ry * 2,
    );

    final glow = Paint()
      ..shader = RadialGradient(
        colors: [
          _stateGlow.withValues(alpha: 0.28),
          secondaryColor.withValues(alpha: 0.12),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(rect);
    canvas.drawOval(rect, glow);
  }

  void _drawOuterHalo(Canvas canvas, Offset center, double coreR) {
    final haloBoost = switch (orbState) {
      OrbState.idle => 0.30,
      OrbState.listening => 0.44,
      OrbState.thinking => 0.42,
    };
    final haloR = coreR * (1.92 + pulse * 0.16);
    final outerPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          _stateGlow.withValues(alpha: haloBoost),
          secondaryColor.withValues(alpha: haloBoost * 0.55),
          primaryColor.withValues(alpha: haloBoost * 0.22),
          Colors.transparent,
        ],
        stops: const [0.0, 0.42, 0.72, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: haloR));
    canvas.drawCircle(center, haloR, outerPaint);

    // Secondary offset violet flare for chromatic glass richness.
    final flareOffset = Offset(
      math.cos(time * 0.7) * coreR * 0.28,
      math.sin(time * 0.7) * coreR * 0.22,
    );
    final flarePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          secondaryColor.withValues(alpha: 0.20 + pulse * 0.08),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(center: center + flareOffset, radius: coreR * 1.45),
      );
    canvas.drawCircle(center + flareOffset, coreR * 1.45, flarePaint);
  }

  void _drawListeningRipples(Canvas canvas, Offset center, double coreR) {
    for (var i = 0; i < 3; i++) {
      final t = (time * 0.75 + i / 3.0) % 1.0;
      final r = coreR * (1.06 + t * 0.72);
      final alpha = (1.0 - t) * 0.42;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6 - t * 0.8
        ..color = highlightColor.withValues(alpha: alpha);
      canvas.drawCircle(center, r, paint);
    }
  }

  void _drawTapRipple(Canvas canvas, Offset center, double coreR) {
    final r = coreR * (0.95 + tapRipple * 0.92);
    final alpha = (1.0 - tapRipple) * 0.78;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8 * (1.0 - tapRipple * 0.6)
      ..color = Colors.white.withValues(alpha: alpha);
    canvas.drawCircle(center, r, paint);

    final inner = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = highlightColor.withValues(alpha: alpha * 0.7);
    canvas.drawCircle(center, r * 0.86, inner);
  }

  void _drawSphereCore(Canvas canvas, Offset center, double coreR) {
    final sphereRect = Rect.fromCircle(center: center, radius: coreR);

    // Clip all interior liquid energy inside the glass sphere.
    canvas.save();
    canvas.clipPath(Path()..addOval(sphereRect));

    // Deep obsidian translucent base fill.
    final baseFill = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.28, -0.34),
        radius: 1.15,
        colors: [
          primaryColor.withValues(alpha: 0.72),
          secondaryColor.withValues(alpha: 0.48),
          const Color(0xFF0A1434),
          const Color(0xFF030712),
        ],
        stops: const [0.0, 0.35, 0.74, 1.0],
      ).createShader(sphereRect);
    canvas.drawRect(sphereRect, baseFill);

    // Swirling liquid plasma blobs inside the glass orb.
    _drawFluidEnergyBlob(
      canvas,
      center,
      coreR,
      angle: time * 1.15,
      orbitDist: 0.34,
      blobRadius: 0.82,
      color: orbState == OrbState.listening
          ? HaibulColors.cyan.withValues(alpha: 0.72)
          : primaryColor.withValues(alpha: 0.66),
    );
    _drawFluidEnergyBlob(
      canvas,
      center,
      coreR,
      angle: -time * 0.92 + 2.1,
      orbitDist: 0.38,
      blobRadius: 0.76,
      color: secondaryColor.withValues(alpha: 0.68),
    );
    _drawFluidEnergyBlob(
      canvas,
      center,
      coreR,
      angle: time * 1.6 + 4.2,
      orbitDist: 0.28,
      blobRadius: 0.60,
      color: highlightColor.withValues(alpha: 0.56 + pulse * 0.16),
    );

    // Swirling curved luminous energy filaments inside the sphere.
    _drawInnerFilaments(canvas, center, coreR);

    // Central luminous AI heartbeat core.
    final heartR = coreR * (0.42 + pulse * 0.08);
    final heartPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withValues(alpha: orbState == OrbState.thinking ? 0.92 : 0.74),
          highlightColor.withValues(alpha: 0.58),
          _stateGlow.withValues(alpha: 0.22),
          Colors.transparent,
        ],
        stops: const [0.0, 0.32, 0.68, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: heartR));
    canvas.drawCircle(center, heartR, heartPaint);

    // Lower-right caustic bounce light (glass refraction feel).
    final causticCenter = center + Offset(coreR * 0.34, coreR * 0.44);
    final causticPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          highlightColor.withValues(alpha: 0.38),
          secondaryColor.withValues(alpha: 0.22),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: causticCenter, radius: coreR * 0.62));
    canvas.drawCircle(causticCenter, coreR * 0.62, causticPaint);

    // Top-left soft Apple Vision Pro curved specular reflection.
    final specCenter = center + Offset(-coreR * 0.32, -coreR * 0.38);
    final specRect = Rect.fromCenter(
      center: specCenter,
      width: coreR * 0.88,
      height: coreR * 0.48,
    );
    canvas.save();
    canvas.translate(specCenter.dx, specCenter.dy);
    canvas.rotate(-0.56);
    canvas.translate(-specCenter.dx, -specCenter.dy);
    final specPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: 0.72),
          Colors.white.withValues(alpha: 0.14),
          Colors.transparent,
        ],
      ).createShader(specRect);
    canvas.drawOval(specRect, specPaint);
    canvas.restore();

    // Small crisp glint dot for wet-glass finish.
    canvas.drawCircle(
      center + Offset(-coreR * 0.42, -coreR * 0.16),
      coreR * 0.055,
      Paint()..color = Colors.white.withValues(alpha: 0.82),
    );

    canvas.restore();

    // Thin Fresnel glass edge rim glow around sphere perimeter.
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..shader = SweepGradient(
        transform: GradientRotation(time * 0.8),
        colors: [
          Colors.white.withValues(alpha: 0.78),
          highlightColor.withValues(alpha: 0.48),
          secondaryColor.withValues(alpha: 0.56),
          primaryColor.withValues(alpha: 0.25),
          Colors.white.withValues(alpha: 0.78),
        ],
      ).createShader(sphereRect);
    canvas.drawCircle(center, coreR - 0.6, rimPaint);

    // Subtle crisp outer glass boundary hairline.
    canvas.drawCircle(
      center,
      coreR + 2.5,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = highlightColor.withValues(alpha: 0.22 + pulse * 0.12),
    );
  }

  void _drawFluidEnergyBlob(
    Canvas canvas,
    Offset center,
    double coreR, {
    required double angle,
    required double orbitDist,
    required double blobRadius,
    required Color color,
  }) {
    final offset = Offset(
      math.cos(angle) * coreR * orbitDist,
      math.sin(angle * 1.2) * coreR * orbitDist * 0.86,
    );
    final r = coreR * blobRadius;
    final paint = Paint()
      ..blendMode = BlendMode.screen
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0.18), Colors.transparent],
        stops: const [0.0, 0.52, 1.0],
      ).createShader(Rect.fromCircle(center: center + offset, radius: r));
    canvas.drawCircle(center + offset, r, paint);
  }

  void _drawInnerFilaments(Canvas canvas, Offset center, double coreR) {
    final count = orbState == OrbState.thinking ? 4 : 3;
    final ribbonPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < count; i++) {
      final path = Path();
      final basePhase = time * (i.isEven ? 1.4 : -1.1) + i * 2.09;
      final steps = performanceMode ? 18 : 26;
      for (var s = 0; s <= steps; s++) {
        final t = s / steps;
        final lon = t * math.pi * 2 + basePhase;
        final lat = math.sin(lon * 2.0 + basePhase) * 0.55;
        final p = _project3D(
          x: math.cos(lat) * math.cos(lon) * coreR * 0.82,
          y: math.sin(lat) * coreR * 0.82,
          z: math.cos(lat) * math.sin(lon) * coreR * 0.82,
          tiltX: 0.45 + i * 0.35,
          tiltZ: i * 0.6 + time * 0.35,
        );
        final pt = Offset(center.dx + p.x, center.dy + p.y);
        if (s == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      ribbonPaint
        ..strokeWidth = orbState == OrbState.thinking ? 1.65 : 1.15
        ..color = (i.isEven ? highlightColor : secondaryColor)
            .withValues(alpha: orbState == OrbState.thinking ? 0.42 : 0.24);
      canvas.drawPath(path, ribbonPaint);
    }
  }

  void _drawProjectedRings(
    Canvas canvas,
    Offset center,
    double coreR, {
    required bool frontHalf,
  }) {
    final segments = performanceMode ? 48 : 68;
    final ringCount = performanceMode ? 3 : _rings.length;

    for (var rIdx = 0; rIdx < ringCount; rIdx++) {
      final cfg = _rings[rIdx];
      final ringR = coreR *
          (cfg.radiusScale +
              (orbState == OrbState.listening ? pulse * 0.05 : pulse * 0.02));
      final spin = time * cfg.spinSpeed;
      final dynamicTiltZ = cfg.tiltZ + math.sin(time * 0.45 + rIdx) * 0.14;
      final color = cfg.primary ? highlightColor : secondaryColor;

      final pts = <_ProjectedPoint>[];
      for (var i = 0; i <= segments; i++) {
        final theta = (i / segments) * math.pi * 2;
        final p = _project3D(
          x: math.cos(theta) * ringR,
          y: 0,
          z: math.sin(theta) * ringR,
          tiltX: cfg.tiltX,
          tiltZ: dynamicTiltZ,
          spinY: spin,
        );
        pts.add(p);
      }

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      for (var i = 0; i < segments; i++) {
        final a = pts[i];
        final b = pts[i + 1];
        final midZ = (a.z + b.z) * 0.5;
        final isFront = midZ >= 0;
        if (isFront != frontHalf) continue;

        final depth = ((midZ / ringR) + 1.0) * 0.5; // 0 = far back, 1 = nearest front
        final baseAlpha = frontHalf ? (0.28 + depth * 0.52) : (0.10 + depth * 0.18);

        // Energy comet wave sweeping smoothly along the orbital glass ring.
        var cometBoost = 0.0;
        if (cfg.hasComet) {
          final theta = (i / segments) * math.pi * 2;
          final wave = math.cos(theta - time * (cfg.spinSpeed * 2.4));
          if (wave > 0.65) {
            cometBoost = ((wave - 0.65) / 0.35);
          }
        }

        final segmentColor = cometBoost > 0.05
            ? Color.lerp(color, Colors.white, cometBoost * 0.78)!
            : color;

        // Soft glowing glass band stroke.
        paint
          ..strokeWidth = cfg.strokeWidth * (0.75 + depth * 0.45) +
              (cometBoost * (orbState == OrbState.thinking ? 2.4 : 1.5))
          ..color = segmentColor.withValues(
            alpha: (baseAlpha + cometBoost * 0.45).clamp(0.0, 0.96),
          );

        canvas.drawLine(
          Offset(center.dx + a.x, center.dy + a.y),
          Offset(center.dx + b.x, center.dy + b.y),
          paint,
        );

        // Extra thin crystalline highlight on front double-ring.
        if (cfg.isDouble && frontHalf && i.isEven) {
          paint
            ..strokeWidth = 0.75
            ..color = Colors.white.withValues(alpha: baseAlpha * 0.65);
          canvas.drawLine(
            Offset(center.dx + a.x * 1.028, center.dy + a.y * 1.028),
            Offset(center.dx + b.x * 1.028, center.dy + b.y * 1.028),
            paint,
          );
        }
      }
    }
  }

  void _drawProjectedParticles(
    Canvas canvas,
    Offset center,
    double coreR, {
    required bool frontHalf,
  }) {
    final count = performanceMode ? 14 : _particles.length;
    final paint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < count; i++) {
      final pt = _particles[i];
      final angle = pt.angleOffset + time * pt.speed;
      final r = coreR * pt.orbitRadius;
      final p = _project3D(
        x: math.cos(angle) * r,
        y: math.sin(angle * 2) * coreR * 0.08,
        z: math.sin(angle) * r,
        tiltX: pt.tiltX,
        tiltZ: pt.tiltZ,
      );
      final isFront = p.z >= 0;
      if (isFront != frontHalf) continue;

      final depth = ((p.z / r) + 1.0) * 0.5;
      final particleColor = pt.isSecondary ? secondaryColor : highlightColor;
      final radius = pt.size * (0.65 + depth * 0.75);
      final pos = Offset(center.dx + p.x, center.dy + p.y);

      // Soft spark glow.
      paint.color = particleColor.withValues(alpha: (0.14 + depth * 0.28));
      canvas.drawCircle(pos, radius * 2.4, paint);

      // Crisp bright core speck.
      paint.color = Colors.white.withValues(alpha: 0.35 + depth * 0.60);
      canvas.drawCircle(pos, radius * 0.85, paint);
    }
  }

  _ProjectedPoint _project3D({
    required double x,
    required double y,
    required double z,
    required double tiltX,
    required double tiltZ,
    double spinY = 0,
  }) {
    // Rotate around Y axis.
    final cosY = math.cos(spinY);
    final sinY = math.sin(spinY);
    final x1 = x * cosY + z * sinY;
    final z1 = -x * sinY + z * cosY;

    // Tilt around X axis.
    final cosX = math.cos(tiltX);
    final sinX = math.sin(tiltX);
    final y2 = y * cosX - z1 * sinX;
    final z2 = y * sinX + z1 * cosX;

    // Tilt around Z axis.
    final cosZ = math.cos(tiltZ);
    final sinZ = math.sin(tiltZ);
    final x3 = x1 * cosZ - y2 * sinZ;
    final y3 = x1 * sinZ + y2 * cosZ;

    // Gentle perspective projection for authentic spherical depth.
    const fov = 560.0;
    final scale = fov / (fov - z2.clamp(-240.0, 240.0));
    return _ProjectedPoint(x3 * scale, y3 * scale, z2);
  }

  @override
  bool shouldRepaint(covariant _AiOrbPainter oldDelegate) {
    return oldDelegate.time != time ||
        oldDelegate.pulse != pulse ||
        oldDelegate.tapRipple != tapRipple ||
        oldDelegate.orbState != orbState ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.performanceMode != performanceMode ||
        oldDelegate.showShadowPedestal != showShadowPedestal;
  }
}

class _ProjectedPoint {
  const _ProjectedPoint(this.x, this.y, this.z);
  final double x;
  final double y;
  final double z;
}
