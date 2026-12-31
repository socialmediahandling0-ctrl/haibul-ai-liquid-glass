import 'package:material_ui/material_ui.dart';
import '../config/app_config.dart';
import '../models/orb_state.dart';
import '../state/app_state.dart';
import '../theme/haibul_theme.dart';
import '../utils/spatial_route.dart';
import '../widgets/liquid_glass.dart';
import 'account_screen.dart';
import 'subscription_screen.dart';
import 'voice_settings_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.onScrollOffset});

  final ValueChanged<double> onScrollOffset;

  @override
  Widget build(BuildContext context) {
    final state = HaibulScope.of(context);
    final online = state.backendHealth.online;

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
                  accentColor: online
                      ? HaibulColors.statusOnline
                      : HaibulColors.statusStandby,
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
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: online
                                  ? HaibulColors.statusOnline
                                  : HaibulColors.statusStandby,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              online
                                  ? 'Backend Online (HTTPS)'
                                  : 'Provider Not Connected',
                              style: const TextStyle(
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
                              color: (online
                                      ? HaibulColors.statusOnline
                                      : HaibulColors.statusStandby)
                                  .withValues(alpha: 0.16),
                              border: Border.all(
                                color: (online
                                        ? HaibulColors.statusOnline
                                        : HaibulColors.statusStandby)
                                    .withValues(alpha: 0.45),
                              ),
                            ),
                            child: Text(
                              online ? 'CONNECTED' : 'UI MODE',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.9,
                                color: online
                                    ? HaibulColors.statusOnline
                                    : HaibulColors.statusStandby,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'No API keys are bundled in this APK and no fake AI responses are generated. Deploy the included backend/ proxy with environment-managed secrets and HTTPS.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: HaibulColors.mutedIce,
                        ),
                      ),
                      if (state.hasBackendConfigured) ...[
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: state.refreshBackendHealth,
                          icon: const Icon(Icons.refresh_rounded, size: 16),
                          label: const Text('Check Backend Health'),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                // Account, Subscription & Voice shortcuts
                const _SectionLabel(text: 'ACCOUNT, PLANS & VOICE'),
                const SizedBox(height: 10),
                LiquidGlassContainer(
                  borderRadius: 24,
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  accentColor: HaibulColors.cyan,
                  secondaryAccent: HaibulColors.violet,
                  child: Column(
                    children: [
                      _NavTile(
                        icon: Icons.person_outline_rounded,
                        title: 'Account & Privacy',
                        subtitle: state.isSignedIn
                            ? state.currentUser!.email
                            : 'Sign in, profile, account deletion & Keystore',
                        onTap: () => Navigator.of(context).push(
                          buildSpatialRoute<void>(const AccountScreen()),
                        ),
                      ),
                      _divider(),
                      _NavTile(
                        icon: Icons.workspace_premium_outlined,
                        title: 'Subscription Plans',
                        subtitle:
                            'FREE / PRO / PREMIUM • Server-verified Play Billing',
                        onTap: () => Navigator.of(context).push(
                          buildSpatialRoute<void>(const SubscriptionScreen()),
                        ),
                      ),
                      _divider(),
                      _NavTile(
                        icon: Icons.record_voice_over_outlined,
                        title: 'Language & Voice',
                        subtitle:
                            'Locale: ${state.voiceLocale} • Native mic & TTS controls',
                        onTap: () => Navigator.of(context).push(
                          buildSpatialRoute<void>(const VoiceSettingsScreen()),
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
                      _infoRow('Version', '${AppConfig.appVersion} (Production Ready)'),
                      const SizedBox(height: 10),
                      _infoRow('Package ID', AppConfig.applicationId),
                      const SizedBox(height: 10),
                      _infoRow('Framework', 'Flutter Material 3'),
                      const SizedBox(height: 10),
                      _infoRow(
                        'Orb Rendering',
                        'Pseudo-3D Canvas projection (CustomPainter + layered gradients)',
                      ),
                      const SizedBox(height: 10),
                      _infoRow(
                        'Local Security',
                        state.secureStorage.isHardwareBackedPlatform
                            ? 'Android Keystore AES-256-GCM'
                            : 'Volatile session memory (Web/Host)',
                      ),
                      const SizedBox(height: 10),
                      _infoRow(
                        'Speech Engine',
                        state.voiceService.isSupported
                            ? 'Android SpeechRecognizer + TTS'
                            : 'Unavailable on this host',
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

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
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
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: HaibulColors.mutedIce,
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
