import 'package:material_ui/material_ui.dart';
import '../models/assistant_profile.dart';
import '../models/chat_message.dart';
import '../models/orb_state.dart';
import '../state/app_state.dart';
import '../theme/haibul_theme.dart';
import '../widgets/ai_orb.dart';
import '../widgets/assistant_visuals.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/space_background.dart';
import '../widgets/voice_waveform.dart';

/// Individual Liquid Glass chat screen for each assistant.
/// Never fabricates fake AI replies; stores real local user drafts in History
/// and clearly states that an AI backend endpoint must be connected.
class AssistantChatScreen extends StatefulWidget {
  const AssistantChatScreen({super.key, required this.profile});

  final AssistantProfile profile;

  @override
  State<AssistantChatScreen> createState() => _AssistantChatScreenState();
}

class _AssistantChatScreenState extends State<AssistantChatScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _voiceActive = false;

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendDraft(HaibulAppState state) {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    state.addUserDraft(widget.profile.id, text);
    _inputController.clear();
    setState(() => _voiceActive = false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  void _usePrompt(String prompt) {
    _inputController
      ..text = prompt
      ..selection = TextSelection.collapsed(offset: prompt.length);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = HaibulScope.of(context);
    final profile = widget.profile;
    final entries = state.entriesFor(profile.id);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SpaceBackground(
        accentTint: profile.primaryColor,
        secondaryTint: profile.secondaryColor,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Padding(
                padding: EdgeInsets.only(bottom: bottomInset),
                child: Column(
                  children: [
                    // Glass top bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: LiquidGlassContainer(
                        borderRadius: 24,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 9,
                        ),
                        accentColor: profile.primaryColor,
                        secondaryAccent: profile.secondaryColor,
                        surfaceAlpha: 0.11,
                        child: Row(
                          children: [
                            GlassIconButton(
                              icon: Icons.arrow_back_ios_new_rounded,
                              tooltip: 'Back',
                              size: 38,
                              accentColor: profile.primaryColor,
                              onTap: () => Navigator.of(context).pop(),
                            ),
                            const SizedBox(width: 10),
                            AssistantVisualEmblem(profile: profile, size: 38),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    profile.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.4,
                                      color: HaibulColors.frostWhite,
                                    ),
                                  ),
                                  Text(
                                    profile.role,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: profile.highlightColor
                                          .withValues(alpha: 0.85),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: HaibulColors.statusStandby
                                    .withValues(alpha: 0.16),
                                border: Border.all(
                                  color: HaibulColors.statusStandby
                                      .withValues(alpha: 0.42),
                                  width: 0.8,
                                ),
                              ),
                              child: const Text(
                                'LOCAL',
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
                      ),
                    ),

                    // Honest backend connection banner
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: LiquidGlassContainer(
                        borderRadius: 18,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        accentColor: HaibulColors.statusStandby,
                        secondaryAccent: profile.primaryColor,
                        surfaceAlpha: 0.08,
                        glowIntensity: 0.06,
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 16,
                              color: HaibulColors.statusStandby,
                            ),
                            const SizedBox(width: 9),
                            const Expanded(
                              child: Text(
                                'AI backend not connected. Drafts save locally with no simulated replies.',
                                style: TextStyle(
                                  fontSize: 11.8,
                                  color: HaibulColors.mutedIce,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                state.setTab(3);
                                Navigator.of(context).pop();
                              },
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'Settings',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: profile.highlightColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Chat canvas
                    Expanded(
                      child: entries.isEmpty
                          ? _EmptyChatHero(
                              profile: profile,
                              voiceActive: _voiceActive,
                              performanceMode: state.performanceMode,
                              onSelectPrompt: _usePrompt,
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                              itemCount: entries.length,
                              itemBuilder: (context, index) {
                                final entry = entries[index];
                                final isUser =
                                    entry.kind == MessageKind.userDraft;
                                return Align(
                                  alignment: isUser
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 520,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                        child: isUser
                                            ? LiquidGlassContainer(
                                                borderRadius: 20,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 15,
                                                  vertical: 11,
                                                ),
                                                accentColor:
                                                    profile.primaryColor,
                                                secondaryAccent:
                                                    profile.secondaryColor,
                                                surfaceAlpha: 0.16,
                                                child: Text(
                                                  entry.text,
                                                  style: const TextStyle(
                                                    fontSize: 14.5,
                                                    height: 1.4,
                                                    color:
                                                        HaibulColors.frostWhite,
                                                  ),
                                                ),
                                              )
                                            : entry.kind ==
                                                    MessageKind.assistantReply
                                                ? LiquidGlassContainer(
                                                    borderRadius: 20,
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 15,
                                                      vertical: 11,
                                                    ),
                                                    accentColor:
                                                        profile.highlightColor,
                                                    secondaryAccent:
                                                        profile.primaryColor,
                                                    surfaceAlpha: 0.10,
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(
                                                          entry.text.isEmpty &&
                                                                  entry
                                                                      .isStreaming
                                                              ? 'Thinking…'
                                                              : entry.text,
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 14.5,
                                                            height: 1.45,
                                                            color: HaibulColors
                                                                .frostWhite,
                                                          ),
                                                        ),
                                                        if (!entry
                                                                .isStreaming &&
                                                            entry.text
                                                                .isNotEmpty) ...[
                                                          const SizedBox(
                                                              height: 6),
                                                          InkWell(
                                                            onTap: () => state
                                                                    .isSpeaking
                                                                ? state
                                                                    .stopSpeaking()
                                                                : state
                                                                    .speakText(
                                                                    entry.text,
                                                                  ),
                                                            child: Row(
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              children: [
                                                                Icon(
                                                                  state.isSpeaking
                                                                      ? Icons
                                                                          .stop_circle_outlined
                                                                      : Icons
                                                                          .volume_up_outlined,
                                                                  size: 14,
                                                                  color: profile
                                                                      .highlightColor,
                                                                ),
                                                                const SizedBox(
                                                                    width: 4),
                                                                Text(
                                                                  state.isSpeaking
                                                                      ? 'Stop'
                                                                      : 'Speak',
                                                                  style:
                                                                      TextStyle(
                                                                    fontSize:
                                                                        11,
                                                                    color: profile
                                                                        .highlightColor,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ],
                                                    ),
                                                  )
                                                : Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 13,
                                                vertical: 9,
                                              ),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                                color: Colors.white
                                                    .withValues(alpha: 0.045),
                                                border: Border.all(
                                                  color: profile.highlightColor
                                                      .withValues(alpha: 0.18),
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Icon(
                                                    Icons.cloud_off_rounded,
                                                    size: 14,
                                                    color: profile.highlightColor
                                                        .withValues(alpha: 0.78),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Flexible(
                                                    child: Text(
                                                      entry.text,
                                                      style: const TextStyle(
                                                        fontSize: 12,
                                                        height: 1.38,
                                                        color: HaibulColors
                                                            .mutedIce,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),

                    // Optional active voice waveform bar
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: _voiceActive
                          ? Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                              child: LiquidGlassContainer(
                                borderRadius: 20,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                accentColor: profile.primaryColor,
                                secondaryAccent: profile.secondaryColor,
                                surfaceAlpha: 0.12,
                                child: Row(
                                  children: [
                                    VoiceWaveform(
                                      active: true,
                                      barCount: 20,
                                      height: 22,
                                      barWidth: 2.6,
                                      spacing: 3.0,
                                      primaryColor: profile.highlightColor,
                                      secondaryColor: profile.primaryColor,
                                    ),
                                    const SizedBox(width: 12),
                                    const Expanded(
                                      child: Text(
                                        'Voice visual active • Mic not configured',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: HaibulColors.mutedIce,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),

                    // Composer bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
                      child: LiquidGlassContainer(
                        borderRadius: 28,
                        padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                        accentColor: profile.primaryColor,
                        secondaryAccent: profile.secondaryColor,
                        surfaceAlpha: 0.11,
                        child: Row(
                          children: [
                            GlassIconButton(
                              icon: _voiceActive
                                  ? Icons.stop_rounded
                                  : Icons.mic_rounded,
                              tooltip: 'Toggle voice visual',
                              size: 40,
                              accentColor: _voiceActive
                                  ? HaibulColors.cyan
                                  : profile.primaryColor,
                              onTap: () =>
                                  setState(() => _voiceActive = !_voiceActive),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _inputController,
                                textInputAction: TextInputAction.send,
                                onSubmitted: (_) => _sendDraft(state),
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  color: HaibulColors.frostWhite,
                                ),
                                decoration: InputDecoration(
                                  hintText:
                                      'Draft a prompt for ${profile.shortName}...',
                                  border: InputBorder.none,
                                  isDense: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            LiquidPressScale(
                              onTap: () => _sendDraft(state),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: profile.accentGradient,
                                  boxShadow: [
                                    BoxShadow(
                                      color: profile.primaryColor
                                          .withValues(alpha: 0.45),
                                      blurRadius: 12,
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.arrow_upward_rounded,
                                  size: 20,
                                  color: Colors.white,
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
      ),
    );
  }
}

class _EmptyChatHero extends StatelessWidget {
  const _EmptyChatHero({
    required this.profile,
    required this.voiceActive,
    required this.performanceMode,
    required this.onSelectPrompt,
  });

  final AssistantProfile profile;
  final bool voiceActive;
  final bool performanceMode;
  final ValueChanged<String> onSelectPrompt;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
      children: [
        Center(
          child: AiOrb(
            size: 164,
            state: voiceActive ? OrbState.listening : OrbState.idle,
            primaryColor: profile.primaryColor,
            secondaryColor: profile.secondaryColor,
            highlightColor: profile.highlightColor,
            performanceMode: performanceMode,
            showShadowPedestal: false,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          profile.name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: HaibulColors.frostWhite,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          profile.tagline,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.5,
            color: profile.highlightColor.withValues(alpha: 0.85),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'QUICK DRAFT STARTERS',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
            color: HaibulColors.mutedIce.withValues(alpha: 0.78),
          ),
        ),
        const SizedBox(height: 12),
        ...profile.samplePrompts.map(
          (prompt) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: LiquidPressScale(
              onTap: () => onSelectPrompt(prompt),
              child: LiquidGlassContainer(
                borderRadius: 18,
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 12,
                ),
                accentColor: profile.primaryColor,
                secondaryAccent: profile.secondaryColor,
                surfaceAlpha: 0.075,
                glowIntensity: 0.06,
                onTap: () => onSelectPrompt(prompt),
                child: Row(
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: 15,
                      color: profile.highlightColor,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        prompt,
                        style: const TextStyle(
                          fontSize: 13.2,
                          color: HaibulColors.frostWhite,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.north_west_rounded,
                      size: 14,
                      color: profile.highlightColor.withValues(alpha: 0.72),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
