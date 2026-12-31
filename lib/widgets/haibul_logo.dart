import 'package:material_ui/material_ui.dart';
import '../theme/haibul_theme.dart';

/// Official HAIBUL AI brand mark (custom uploaded glowing orb logo)
/// framed in a luminous Liquid Glass ring with typography lockup.
class HaibulLogo extends StatelessWidget {
  const HaibulLogo({
    super.key,
    this.markSize = 34,
    this.showSubtitle = false,
  });

  final double markSize;
  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: markSize,
          height: markSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: HaibulColors.violet.withValues(alpha: 0.45),
                blurRadius: 12,
                spreadRadius: -1,
              ),
              BoxShadow(
                color: HaibulColors.electricBlue.withValues(alpha: 0.28),
                blurRadius: 8,
              ),
            ],
            border: Border.all(
              color: HaibulColors.iceBlue.withValues(alpha: 0.42),
              width: 1.0,
            ),
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/images/haibul_logo.png',
              width: markSize,
              height: markSize,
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
