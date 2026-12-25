import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import '../state/app_state.dart';
import '../theme/haibul_theme.dart';

/// Reusable Next-Generation Liquid Glass panel with translucent layered fill,
/// BackdropFilter blur, specular top sheen, and glowing diagonal gradient border.
class LiquidGlassContainer extends StatelessWidget {
  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = 24,
    this.accentColor = HaibulColors.iceBlue,
    this.secondaryAccent = HaibulColors.violet,
    this.blurSigma,
    this.surfaceAlpha = 0.085,
    this.borderWidth = 1.0,
    this.glowIntensity = 0.14,
    this.showTopSheen = true,
    this.onTap,
    this.semanticLabel,
    this.height,
    this.width,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color accentColor;
  final Color secondaryAccent;
  final double? blurSigma;
  final double surfaceAlpha;
  final double borderWidth;
  final double glowIntensity;
  final bool showTopSheen;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HaibulScope>();
    final state = scope?.notifier;
    final effectiveBlur = blurSigma ?? (state?.glassBlurSigma ?? 14.0);
    final allowGlow = state?.ambientGlow ?? true;
    final radius = BorderRadius.circular(borderRadius);

    Widget content = Stack(
      children: [
        // Subtle ambient inner color wash from top-left specular corner.
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: surfaceAlpha * 1.45),
                    accentColor.withValues(alpha: surfaceAlpha * 0.72),
                    secondaryAccent.withValues(alpha: surfaceAlpha * 0.36),
                    HaibulColors.midnightNavy.withValues(alpha: 0.42),
                  ],
                  stops: const [0.0, 0.28, 0.68, 1.0],
                ),
              ),
            ),
          ),
        ),
        if (showTopSheen)
          Positioned(
            top: 0,
            left: borderRadius * 0.55,
            right: borderRadius * 0.55,
            height: 1.4,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.white.withValues(alpha: 0.55),
                      accentColor.withValues(alpha: 0.42),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.32, 0.68, 1.0],
                  ),
                ),
              ),
            ),
          ),
        Padding(
          padding: padding,
          child: child,
        ),
      ],
    );

    if (onTap != null) {
      content = Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: accentColor.withValues(alpha: 0.16),
          highlightColor: Colors.white.withValues(alpha: 0.05),
          child: content,
        ),
      );
    }

    Widget card = Container(
      margin: margin,
      height: height,
      width: width,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.42),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
          if (allowGlow && glowIntensity > 0)
            BoxShadow(
              color: accentColor.withValues(alpha: glowIntensity),
              blurRadius: 22,
              spreadRadius: -6,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: effectiveBlur,
            sigmaY: effectiveBlur,
          ),
          child: CustomPaint(
            foregroundPainter: _LiquidGlassBorderPainter(
              borderRadius: borderRadius,
              borderWidth: borderWidth,
              accentColor: accentColor,
              secondaryAccent: secondaryAccent,
            ),
            child: content,
          ),
        ),
      ),
    );

    if (semanticLabel != null) {
      card = Semantics(
        label: semanticLabel,
        button: onTap != null,
        child: card,
      );
    }

    return card;
  }
}

class _LiquidGlassBorderPainter extends CustomPainter {
  const _LiquidGlassBorderPainter({
    required this.borderRadius,
    required this.borderWidth,
    required this.accentColor,
    required this.secondaryAccent,
  });

  final double borderRadius;
  final double borderWidth;
  final Color accentColor;
  final Color secondaryAccent;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final inset = borderWidth / 2;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(inset),
      Radius.circular((borderRadius - inset).clamp(0, borderRadius)),
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.48),
          accentColor.withValues(alpha: 0.34),
          Colors.white.withValues(alpha: 0.08),
          secondaryAccent.withValues(alpha: 0.30),
        ],
        stops: const [0.0, 0.3, 0.65, 1.0],
      ).createShader(rect);

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassBorderPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.borderWidth != borderWidth ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.secondaryAccent != secondaryAccent;
  }
}

/// Interactive press-scaling wrapper for tactile liquid glass buttons and cards.
class LiquidPressScale extends StatefulWidget {
  const LiquidPressScale({
    super.key,
    required this.child,
    required this.onTap,
    this.pressedScale = 0.965,
  });

  final Widget child;
  final VoidCallback onTap;
  final double pressedScale;

  @override
  State<LiquidPressScale> createState() => _LiquidPressScaleState();
}

class _LiquidPressScaleState extends State<LiquidPressScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Compact circular glass icon button used in top headers and overlays.
class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.size = 42,
    this.accentColor = HaibulColors.iceBlue,
    this.iconColor = HaibulColors.frostWhite,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final double size;
  final Color accentColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final button = LiquidGlassContainer(
      width: size,
      height: size,
      padding: EdgeInsets.zero,
      borderRadius: size / 2,
      accentColor: accentColor,
      glowIntensity: 0.12,
      onTap: onTap,
      semanticLabel: tooltip,
      child: Center(
        child: Icon(icon, size: size * 0.48, color: iconColor),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}
