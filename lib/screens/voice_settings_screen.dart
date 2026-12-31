import 'package:material_ui/material_ui.dart';
import '../services/voice_service.dart';
import '../state/app_state.dart';
import '../theme/haibul_theme.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/space_background.dart';
import '../widgets/voice_waveform.dart';

/// Language, TTS voice, microphone permission, and mute/stop control center.
class VoiceSettingsScreen extends StatelessWidget {
  const VoiceSettingsScreen({super.key});

  static const _locales = [
    ('en-US', 'English (US)'),
    ('en-IN', 'English (India)'),
    ('bn-IN', 'Bengali (India)'),
    ('bn-BD', 'Bengali (Bangladesh)'),
    ('hi-IN', 'Hindi (India)'),
  ];

  @override
  Widget build(BuildContext context) {
    final state = HaibulScope.of(context);
    final permLabel = switch (state.micPermission) {
      VoicePermissionState.granted => 'Granted',
      VoicePermissionState.denied => 'Denied',
      VoicePermissionState.unavailable => 'Unavailable on this host',
      VoicePermissionState.unknown => 'Not checked yet',
    };

    return Scaffold(
      backgroundColor: HaibulColors.spaceBlack,
      body: SpaceBackground(
        accentTint: HaibulColors.cyan,
        secondaryTint: HaibulColors.electricBlue,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 40),
                children: [
                  Row(
                    children: [
                      GlassIconButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                        tooltip: 'Back',
                        size: 40,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Text(
                          'Voice & Language',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: HaibulColors.frostWhite,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Microphone Permission Status
                  LiquidGlassContainer(
                    borderRadius: 22,
                    padding: const EdgeInsets.all(16),
                    accentColor: state.micPermission == VoicePermissionState.granted
                        ? HaibulColors.statusOnline
                        : HaibulColors.cyan,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Microphone Permission: $permLabel',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: HaibulColors.frostWhite,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Android devices use native SpeechRecognizer & TextToSpeech via MethodChannel. Speech recognition is never simulated.',
                          style: TextStyle(
                            fontSize: 12.5,
                            height: 1.4,
                            color: HaibulColors.mutedIce,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            FilledButton.icon(
                              onPressed: state.voiceService.isSupported
                                  ? state.requestMicPermission
                                  : null,
                              icon: const Icon(Icons.mic_rounded, size: 17),
                              label: const Text('Request Mic Permission'),
                            ),
                            OutlinedButton(
                              onPressed: state.refreshVoiceStatus,
                              child: const Text('Refresh'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Language & Speech Controls
                  LiquidGlassContainer(
                    borderRadius: 22,
                    padding: const EdgeInsets.all(16),
                    accentColor: HaibulColors.electricBlue,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Recognition & Speech Language',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: HaibulColors.frostWhite,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _locales.map((pair) {
                            final selected = state.voiceLocale == pair.$1;
                            return ChoiceChip(
                              label: Text(pair.$2),
                              selected: selected,
                              onSelected: (_) => state.setVoiceLocale(pair.$1),
                              selectedColor: HaibulColors.electricBlue
                                  .withValues(alpha: 0.36),
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.06),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: state.isMuted,
                          onChanged: state.setMuted,
                          title: const Text(
                            'Mute Text-to-Speech Output',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: HaibulColors.frostWhite,
                            ),
                          ),
                        ),
                        if (state.availableVoices.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          const Text(
                            'System TTS Voices',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: HaibulColors.iceBlue,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: state.availableVoices.take(8).map((v) {
                              final selected = state.selectedTtsVoice == v;
                              return ChoiceChip(
                                label: Text(v, overflow: TextOverflow.ellipsis),
                                selected: selected,
                                onSelected: (_) => state.setSelectedTtsVoice(v),
                              );
                            }).toList(),
                          ),
                        ],
                        const SizedBox(height: 14),
                        const Center(
                          child: VoiceWaveform(
                            barCount: 20,
                            height: 24,
                            primaryColor: HaibulColors.cyan,
                            secondaryColor: HaibulColors.violet,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: state.voiceService.isSupported
                                  ? () => state.speakText(
                                        'Hello, I am Haibul, your personal AI universe.',
                                      )
                                  : null,
                              icon: const Icon(Icons.volume_up_rounded, size: 17),
                              label: const Text('Test Voice Output'),
                            ),
                            OutlinedButton.icon(
                              onPressed: state.stopSpeaking,
                              icon: const Icon(Icons.stop_rounded, size: 17),
                              label: const Text('Stop / Interrupt'),
                            ),
                          ],
                        ),
                        if (state.voiceError != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            state.voiceError!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: HaibulColors.statusStandby,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
