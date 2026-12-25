import 'package:material_ui/material_ui.dart';
import '../models/assistant_profile.dart';
import '../state/app_state.dart';
import '../theme/haibul_theme.dart';
import '../utils/spatial_route.dart';
import '../widgets/assistant_visuals.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/voice_waveform.dart';
import 'assistant_chat_screen.dart';

class AssistantsScreen extends StatelessWidget {
  const AssistantsScreen({super.key, required this.onScrollOffset});

  final ValueChanged<double> onScrollOffset;

  void _openAssistant(BuildContext context, AssistantProfile profile) {
    HaibulScope.of(context).triggerImpact();
    Navigator.of(context).push(
      buildSpatialRoute<void>(AssistantChatScreen(profile: profile)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width >= 760;

    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.axis == Axis.vertical) onScrollOffset(n.metrics.pixels);
        return false;
      },
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 122),
              children: [
                const Text(
                  'INTELLIGENCE DIRECTORY',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.6,
                    color: HaibulColors.iceBlue,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'AI Universe Assistants',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Four distinct liquid-glass intelligence spaces, each ready for your dedicated workflows and prompts.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 22),
                if (isWide)
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: AssistantProfile.all.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.48,
                    ),
                    itemBuilder: (context, i) => _AssistantDetailCard(
                      profile: AssistantProfile.all[i],
                      onTap: () =>
                          _openAssistant(context, AssistantProfile.all[i]),
                    ),
                  )
                else
                  ...AssistantProfile.all.map(
                    (profile) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _AssistantDetailCard(
                        profile: profile,
                        onTap: () => _openAssistant(context, profile),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AssistantDetailCard extends StatelessWidget {
  const _AssistantDetailCard({
    required this.profile,
    required this.onTap,
  });

  final AssistantProfile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isJarvis = profile.id == AssistantId.jarvis;

    return LiquidPressScale(
      onTap: onTap,
      child: LiquidGlassContainer(
        borderRadius: 26,
        padding: const EdgeInsets.all(18),
        accentColor: profile.primaryColor,
        secondaryAccent: profile.secondaryColor,
        surfaceAlpha: profile.isFlagship ? 0.13 : 0.085,
        borderWidth: profile.isFlagship ? 1.35 : 1.0,
        glowIntensity: profile.isFlagship ? 0.24 : 0.15,
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                AssistantVisualEmblem(profile: profile, size: 54),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              profile.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.4,
                                color: HaibulColors.frostWhite,
                              ),
                            ),
                          ),
                          if (profile.isFlagship) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color:
                                    profile.primaryColor.withValues(alpha: 0.35),
                                border: Border.all(
                                  color: profile.highlightColor
                                      .withValues(alpha: 0.55),
                                  width: 0.8,
                                ),
                              ),
                              child: const Text(
                                'FLAGSHIP',
                                style: TextStyle(
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                  color: HaibulColors.frostWhite,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        profile.role,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: profile.highlightColor.withValues(alpha: 0.88),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: profile.primaryColor.withValues(alpha: 0.22),
                    border: Border.all(
                      color: profile.highlightColor.withValues(alpha: 0.4),
                      width: 0.8,
                    ),
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 17,
                    color: profile.highlightColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              profile.description,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: HaibulColors.frostWhite.withValues(alpha: 0.78),
                    height: 1.42,
                  ),
            ),
            if (isJarvis) ...[
              const SizedBox(height: 12),
              VoiceWaveform(
                barCount: 24,
                height: 18,
                barWidth: 2.5,
                spacing: 3.0,
                primaryColor: profile.highlightColor,
                secondaryColor: profile.primaryColor,
              ),
            ],
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: profile.capabilities
                  .map(
                    (cap) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: profile.primaryColor.withValues(alpha: 0.14),
                        border: Border.all(
                          color: profile.highlightColor.withValues(alpha: 0.28),
                          width: 0.8,
                        ),
                      ),
                      child: Text(
                        cap,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: profile.highlightColor,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
