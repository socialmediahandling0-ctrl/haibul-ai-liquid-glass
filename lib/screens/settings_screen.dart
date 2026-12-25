import 'package:material_ui/material_ui.dart';
import '../models/orb_state.dart';
import '../state/app_state.dart';
import '../theme/haibul_theme.dart';
import '../widgets/liquid_glass.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.onScrollOffset});

  final ValueChanged<double> onScrollOffset;

  @override
  Widget build(BuildContext context) {
    final state = HaibulScope.of(context);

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
                  'SYSTEM CONTROL',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.6,
                    color: HaibulColors.iceBlue,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Settings',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 20),

                // AI Backend & Security Status
                const _SectionLabel(text: 'AI BACKEND & SECURITY'),
                const SizedBox(height: 10),
                LiquidGlassContainer(
                  borderRadius: 24,
                  padding: const EdgeInsets.all(18),
                  accentColor: HaibulColors.statusStandby,
                  secondaryAccent: HaibulColors.electricBlue,
                  surfaceAlpha: 0.09,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: HaibulColors.statusStandby,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Provider Not Connected',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: HaibulColors.frostWhite,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: HaibulColors.statusStandby
                                  .withValues(alpha: 0.16),
                              border: Border.all(
                                color: HaibulColors.statusStandby
                                    .withValues(alpha: 0.45),
                              ),
                            ),
                            child: const Text(
                              'UI MODE',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.9,
                                color: HaibulColors.statusStandby,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'No API keys are bundled in this app and no fake AI responses are generated. Connect your preferred AI backend through a secure proxy endpoint or environment configuration before enabling live chat.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: HaibulColors.mutedIce,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Orb & Motion Preferences
                const _SectionLabel(text: 'ORB & VISUAL ENGINE'),
                const SizedBox(height: 10),
                LiquidGlassContainer(
                  borderRadius: 24,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  accentColor: HaibulColors.electricBlue,
                  secondaryAccent: HaibulColors.violet,
                  child: Column(
                    children: [
                      _ToggleTile(
                        icon: Icons.speed_rounded,
                        title: 'Performance Mode',
                        subtitle:
                            'Lowers blur radius & particle density for maximum battery efficiency',
                        value: state.performanceMode,
                        onChanged: state.setPerformanceMode,
                      ),
                      _divider(),
                      _ToggleTile(
                        icon: Icons.auto_awesome_rounded,
                        title: 'Ambient Nebula Glow',
                        subtitle:
                            'Enable deep-space lighting halos behind Liquid Glass panels',
                        value: state.ambientGlow,
                        onChanged: state.setAmbientGlow,
                      ),
                      _divider(),
                      _ToggleTile(
                        icon: Icons.graphic_eq_rounded,
                        title: 'Voice Waveform Preview',
                        subtitle:
                            'Animate acoustic bars when Listening state is active',
                        value: state.voiceWavePreview,
                        onChanged: state.setVoiceWavePreview,
                      ),
                      _divider(),
                      _ToggleTile(
                        icon: Icons.vibration_rounded,
                        title: 'Haptic Feedback',
                        subtitle:
                            'Subtle tactile feedback on Android orb & tab interactions',
                        value: state.hapticsEnabled,
                        onChanged: state.setHapticsEnabled,
                      ),
                      _divider(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Active AI Orb State',
                              style: TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: HaibulColors.frostWhite,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: OrbState.values.map((orbMode) {
                                final active = state.orbState == orbMode;
                                return ChoiceChip(
                                  label: Text(orbMode.label),
                                  selected: active,
                                  onSelected: (_) => state.setOrbState(orbMode),
                                  selectedColor: HaibulColors.electricBlue
                                      .withValues(alpha: 0.36),
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.06),
                                  side: BorderSide(
                                    color: active
                                        ? HaibulColors.iceBlue
                                            .withValues(alpha: 0.6)
                                        : Colors.white.withValues(alpha: 0.14),
                                  ),
                                  labelStyle: TextStyle(
                                    fontSize: 12,
                                    fontWeight: active
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: active
                                        ? Colors.white
                                        : HaibulColors.mutedIce,
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // About & Rendering Transparency
                const _SectionLabel(text: 'ABOUT HAIBUL AI'),
                const SizedBox(height: 10),
                LiquidGlassContainer(
                  borderRadius: 24,
                  padding: const EdgeInsets.all(18),
                  accentColor: HaibulColors.cyan,
                  secondaryAccent: HaibulColors.violet,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _infoRow('Version', '1.0.0 (Liquid Glass Redesign)'),
                      const SizedBox(height: 10),
                      _infoRow('Framework', 'Flutter Material 3'),
                      const SizedBox(height: 10),
                      _infoRow(
                        'Orb Rendering',
                        'Pseudo-3D Canvas projection (CustomPainter + layered gradients)',
                      ),
                      const SizedBox(height: 10),
                      _infoRow(
                        'Glass Engine',
                        'BackdropFilter + specular hairline border',
                      ),
                      const SizedBox(height: 10),
                      _infoRow(
                        'Speech Input',
                        'Not configured (visual waveform mode active)',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _divider() => Divider(
        height: 1,
        indent: 16,
        endIndent: 16,
        color: Colors.white.withValues(alpha: 0.08),
      );

  Widget _infoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: HaibulColors.mutedIce,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12.8,
              fontWeight: FontWeight.w500,
              color: HaibulColors.frostWhite,
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
        color: HaibulColors.iceBlue,
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  const _ToggleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      value: value,
      onChanged: onChanged,
      activeTrackColor: HaibulColors.electricBlue.withValues(alpha: 0.65),
      activeThumbColor: HaibulColors.frostWhite,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      secondary: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: HaibulColors.electricBlue.withValues(alpha: 0.14),
          border: Border.all(
            color: HaibulColors.iceBlue.withValues(alpha: 0.24),
            width: 0.8,
          ),
        ),
        child: Icon(icon, size: 18, color: HaibulColors.iceBlue),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          color: HaibulColors.frostWhite,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          fontSize: 12,
          color: HaibulColors.mutedIce,
        ),
      ),
    );
  }
}
