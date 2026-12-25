import 'package:material_ui/material_ui.dart';
import '../models/assistant_profile.dart';
import '../theme/haibul_theme.dart';
import 'assistant_visuals.dart';
import 'liquid_glass.dart';
import 'voice_waveform.dart';

/// Compact premium Liquid Glass panel for the 2x2 Home Dashboard assistant grid.
class AssistantGlassCard extends StatelessWidget {
  const AssistantGlassCard({
    super.key,
    required this.profile,
    required this.onTap,
  });

  final AssistantProfile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isFlagship = profile.isFlagship;
    final isJarvis = profile.id == AssistantId.jarvis;

    return LiquidPressScale(
      onTap: onTap,
      child: LiquidGlassContainer(
        borderRadius: 24,
        padding: const EdgeInsets.all(15),
        accentColor: profile.primaryColor,
        secondaryAccent: profile.secondaryColor,
        surfaceAlpha: isFlagship ? 0.125 : 0.085,
        borderWidth: isFlagship ? 1.35 : 1.0,
        glowIntensity: isFlagship ? 0.24 : 0.14,
        onTap: onTap,
        semanticLabel: 'Open ${profile.name} — ${profile.role}',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AssistantVisualEmblem(profile: profile, size: 46),
                const Spacer(),
                if (isFlagship)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        colors: [
                          profile.primaryColor.withValues(alpha: 0.42),
                          profile.secondaryColor.withValues(alpha: 0.42),
                        ],
                      ),
                      border: Border.all(
                        color: profile.highlightColor.withValues(alpha: 0.55),
                        width: 0.8,
                      ),
                    ),
                    child: const Text(
                      'CORE',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: HaibulColors.frostWhite,
                      ),
                    ),
                  )
                else
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.06),
                      border: Border.all(
                        color: profile.highlightColor.withValues(alpha: 0.25),
                        width: 0.8,
                      ),
                    ),
                    child: Icon(
                      Icons.arrow_outward_rounded,
                      size: 13,
                      color: profile.highlightColor.withValues(alpha: 0.9),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            if (isJarvis) ...[
              VoiceWaveform(
                barCount: 14,
                height: 16,
                barWidth: 2.3,
                spacing: 2.6,
                primaryColor: profile.highlightColor,
                secondaryColor: profile.primaryColor,
              ),
              const SizedBox(height: 8),
            ],
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: HaibulColors.frostWhite,
                    shadows: [
                      Shadow(
                        color: profile.primaryColor.withValues(alpha: 0.45),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  profile.role,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.8,
                    height: 1.25,
                    color: profile.highlightColor.withValues(alpha: 0.84),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
