import 'package:material_ui/material_ui.dart';
import '../models/assistant_profile.dart';
import '../models/orb_state.dart';
import '../state/app_state.dart';
import '../theme/haibul_theme.dart';
import '../utils/spatial_route.dart';
import '../widgets/ai_orb.dart';
import '../widgets/assistant_card.dart';
import '../widgets/haibul_logo.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/voice_waveform.dart';
import 'assistant_chat_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.onScrollOffset,
    required this.onOpenSettings,
    required this.onOpenAssistants,
  });

  final ValueChanged<double> onScrollOffset;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenAssistants;

  void _openAssistant(BuildContext context, AssistantProfile profile) {
    HaibulScope.of(context).triggerImpact();
    Navigator.of(context).push(
      buildSpatialRoute<void>(AssistantChatScreen(profile: profile)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = HaibulScope.of(context);
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= 760;
    final isCompactPhone = size.width < 380;

    // Responsive giant AI Orb sizing that stays balanced across phones and Web preview.
    final orbSize = isWide
        ? 300.0
        : (size.width * 0.72).clamp(216.0, 296.0);

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification.metrics.axis == Axis.vertical) {
          onScrollOffset(notification.metrics.pixels);
        }
        return false;
      },
      child: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(
                isCompactPhone ? 16 : 20,
                14,
                isCompactPhone ? 16 : 20,
                122,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TopHeader(onOpenSettings: onOpenSettings),
                  SizedBox(height: isCompactPhone ? 20 : 26),

                  // Hero Greeting
                  Column(
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            HaibulColors.frostWhite,
                            Color(0xFFD6F1FF),
                            Color(0xFFCBB6FF),
                          ],
                          stops: [0.0, 0.56, 1.0],
                        ).createShader(bounds),
                        child: Text(
                          "Hello, I'm Haibul.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: isWide ? 40 : (isCompactPhone ? 28 : 33),
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.9,
                            height: 1.12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Your Personal AI Universe.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isCompactPhone ? 14 : 15.5,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0.35,
                          color: HaibulColors.iceBlue.withValues(alpha: 0.80),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // Giant Animated 3D-Styled AI Orb Centerpiece
                  Center(
                    child: AiOrb(
                      size: orbSize,
                      state: state.orbState,
                      performanceMode: state.performanceMode,
                      onTap: state.cycleOrbState,
                    ),
                  ),

                  // Live orb state status caption
                  Center(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 260),
                      child: Text(
                        state.orbState.statusLine,
                        key: ValueKey(state.orbState),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.8,
                          letterSpacing: 0.25,
                          color: HaibulColors.mutedIce.withValues(alpha: 0.84),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // State switcher chips (Idle / Listening / Thinking)
                  Center(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: OrbState.values.map((orbMode) {
                        final selected = state.orbState == orbMode;
                        final accent = switch (orbMode) {
                          OrbState.idle => HaibulColors.electricBlue,
                          OrbState.listening => HaibulColors.cyan,
                          OrbState.thinking => HaibulColors.violet,
                        };
                        return _OrbModeChip(
                          mode: orbMode,
                          selected: selected,
                          accent: accent,
                          onTap: () => state.setOrbState(orbMode),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Voice Activation Glass Pill Button
                  Center(
                    child: _VoiceActivationButton(
                      isListening: state.orbState == OrbState.listening,
                      showWaveform: state.voiceWavePreview,
                      onTap: state.toggleListening,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Section Header
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'NEURAL ASSISTANTS',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.6,
                                color: HaibulColors.iceBlue,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Choose Your Intelligence',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                                color: HaibulColors.frostWhite,
                              ),
                            ),
                          ],
                        ),
                      ),
                      LiquidPressScale(
                        onTap: onOpenAssistants,
                        child: LiquidGlassContainer(
                          borderRadius: 16,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          surfaceAlpha: 0.08,
                          glowIntensity: 0.08,
                          onTap: onOpenAssistants,
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'View All',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: HaibulColors.iceBlue,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 15,
                                color: HaibulColors.iceBlue,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // 4 Premium Liquid Glass Assistant Panels
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: AssistantProfile.all.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isWide ? 4 : 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: isWide ? 0.94 : (isCompactPhone ? 0.88 : 0.96),
                    ),
                    itemBuilder: (context, index) {
                      final profile = AssistantProfile.all[index];
                      return AssistantGlassCard(
                        profile: profile,
                        onTap: () => _openAssistant(context, profile),
                      );
                    },
                  ),

                  const SizedBox(height: 22),

                  // Quick AI Actions
                  const Text(
                    'QUICK ACTIONS',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.6,
                      color: HaibulColors.iceBlue,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _QuickActionChip(
                          icon: Icons.edit_note_rounded,
                          label: 'Plan Day',
                          accent: HaibulColors.cyan,
                          onTap: () => _openAssistant(
                            context,
                            AssistantProfile.byId(AssistantId.maya),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _QuickActionChip(
                          icon: Icons.mic_rounded,
                          label: 'Voice Mode',
                          accent: HaibulColors.brightAzure,
                          onTap: () => _openAssistant(
                            context,
                            AssistantProfile.byId(AssistantId.jarvis),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _QuickActionChip(
                          icon: Icons.code_rounded,
                          label: 'Tech & Code',
                          accent: HaibulColors.crimson,
                          onTap: () => _openAssistant(
                            context,
                            AssistantProfile.byId(AssistantId.ultron),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _QuickActionChip(
                          icon: Icons.auto_awesome_rounded,
                          label: 'Unified Core',
                          accent: HaibulColors.violet,
                          onTap: () => _openAssistant(
                            context,
                            AssistantProfile.byId(AssistantId.haibul),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (state.activeConversations.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    const Text(
                      'RECENT CONVERSATIONS',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.6,
                        color: HaibulColors.iceBlue,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...state.activeConversations.take(3).map((thread) {
                      final profile = AssistantProfile.byId(thread.assistantId);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: LiquidPressScale(
                          onTap: () {
                            state.openConversation(thread);
                            _openAssistant(context, profile);
                          },
                          child: LiquidGlassContainer(
                            borderRadius: 18,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            accentColor: profile.primaryColor,
                            secondaryAccent: profile.secondaryColor,
                            surfaceAlpha: 0.08,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 16,
                                  color: profile.highlightColor,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    thread.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: HaibulColors.frostWhite,
                                    ),
                                  ),
                                ),
                                Text(
                                  profile.shortName,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: profile.highlightColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopHeader extends StatelessWidget {
  const _TopHeader({required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(
          child: HaibulLogo(markSize: 32, showSubtitle: true),
        ),
        const SizedBox(width: 10),
        Tooltip(
          message: 'UI Online • Connect an AI backend in Settings for live replies',
          child: LiquidGlassContainer(
            borderRadius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            accentColor: HaibulColors.statusOnline,
            secondaryAccent: HaibulColors.cyan,
            surfaceAlpha: 0.09,
            glowIntensity: 0.14,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _PulsingStatusDot(),
                SizedBox(width: 6),
                Text(
                  'ONLINE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: HaibulColors.frostWhite,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        GlassIconButton(
          icon: Icons.tune_rounded,
          tooltip: 'Settings',
          size: 40,
          onTap: onOpenSettings,
        ),
      ],
    );
  }
}

class _PulsingStatusDot extends StatefulWidget {
  const _PulsingStatusDot();

  @override
  State<_PulsingStatusDot> createState() => _PulsingStatusDotState();
}

class _PulsingStatusDotState extends State<_PulsingStatusDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final v = _controller.value;
        return Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: HaibulColors.statusOnline,
            boxShadow: [
              BoxShadow(
                color: HaibulColors.statusOnline
                    .withValues(alpha: 0.45 + v * 0.45),
                blurRadius: 6 + v * 5,
                spreadRadius: v * 1.4,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OrbModeChip extends StatelessWidget {
  const _OrbModeChip({
    required this.mode,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final OrbState mode;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LiquidPressScale(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          gradient: selected
              ? LinearGradient(
                  colors: [
                    accent.withValues(alpha: 0.36),
                    HaibulColors.violet.withValues(alpha: 0.22),
                  ],
                )
              : null,
          color: selected ? null : Colors.white.withValues(alpha: 0.05),
          border: Border.all(
            color: selected
                ? accent.withValues(alpha: 0.68)
                : Colors.white.withValues(alpha: 0.14),
            width: 0.9,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              mode.icon,
              size: 13.5,
              color: selected ? Colors.white : HaibulColors.mutedIce,
            ),
            const SizedBox(width: 6),
            Text(
              mode.label,
              style: TextStyle(
                fontSize: 11.8,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : HaibulColors.mutedIce,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoiceActivationButton extends StatelessWidget {
  const _VoiceActivationButton({
    required this.isListening,
    required this.showWaveform,
    required this.onTap,
  });

  final bool isListening;
  final bool showWaveform;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LiquidPressScale(
      onTap: onTap,
      child: LiquidGlassContainer(
        borderRadius: 32,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
        accentColor: isListening ? HaibulColors.cyan : HaibulColors.electricBlue,
        secondaryAccent:
            isListening ? HaibulColors.electricBlue : HaibulColors.violet,
        surfaceAlpha: isListening ? 0.16 : 0.11,
        borderWidth: 1.25,
        glowIntensity: isListening ? 0.32 : 0.20,
        onTap: onTap,
        semanticLabel: isListening
            ? 'Stop listening visual'
            : 'Activate voice visual mode',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isListening
                      ? const [HaibulColors.cyan, HaibulColors.electricBlue]
                      : const [HaibulColors.electricBlue, HaibulColors.violet],
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isListening
                            ? HaibulColors.cyan
                            : HaibulColors.electricBlue)
                        .withValues(alpha: 0.55),
                    blurRadius: 14,
                  ),
                ],
              ),
              child: Icon(
                isListening ? Icons.stop_rounded : Icons.mic_rounded,
                size: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            if (isListening && showWaveform) ...[
              const VoiceWaveform(
                active: true,
                barCount: 12,
                height: 22,
                barWidth: 2.3,
                spacing: 2.2,
                primaryColor: HaibulColors.cyan,
                secondaryColor: HaibulColors.iceBlue,
              ),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isListening ? 'Listening Visual' : 'Tap to Speak',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13.8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                      color: HaibulColors.frostWhite,
                    ),
                  ),
                  Text(
                    isListening ? 'Tap to return to Idle' : 'Voice wave mode',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: HaibulColors.iceBlue.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.accent,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LiquidPressScale(
      onTap: onTap,
      child: LiquidGlassContainer(
        borderRadius: 20,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        accentColor: accent,
        secondaryAccent: HaibulColors.violet,
        surfaceAlpha: 0.085,
        glowIntensity: 0.1,
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: accent),
            const SizedBox(width: 7),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12.2,
                fontWeight: FontWeight.w600,
                color: HaibulColors.frostWhite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

