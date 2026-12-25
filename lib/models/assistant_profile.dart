import 'package:material_ui/material_ui.dart';
import '../theme/haibul_theme.dart';

enum AssistantId {
  maya,
  jarvis,
  ultron,
  haibul,
}

/// Visual and functional metadata for each HAIBUL AI universe assistant.
class AssistantProfile {
  const AssistantProfile({
    required this.id,
    required this.name,
    required this.shortName,
    required this.role,
    required this.tagline,
    required this.description,
    required this.primaryColor,
    required this.secondaryColor,
    required this.highlightColor,
    required this.capabilities,
    required this.samplePrompts,
    this.isFlagship = false,
  });

  final AssistantId id;
  final String name;
  final String shortName;
  final String role;
  final String tagline;
  final String description;
  final Color primaryColor;
  final Color secondaryColor;
  final Color highlightColor;
  final List<String> capabilities;
  final List<String> samplePrompts;
  final bool isFlagship;

  LinearGradient get accentGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primaryColor, secondaryColor],
      );

  static const List<AssistantProfile> all = [
    AssistantProfile(
      id: AssistantId.maya,
      name: 'MAYA AI',
      shortName: 'MAYA',
      role: 'Personal Intelligence',
      tagline: 'Intuitive clarity & daily orchestration',
      description:
          'Designed for thoughtful planning, creative synthesis, and calm personal organization wrapped in a cyan-violet neural aura.',
      primaryColor: HaibulColors.cyan,
      secondaryColor: HaibulColors.violet,
      highlightColor: Color(0xFFA5F3FC),
      capabilities: ['Planning', 'Writing', 'Synthesis'],
      samplePrompts: [
        'Plan a focused morning routine for deep work',
        'Summarize my top priorities for today',
        'Draft a concise message to my team',
      ],
    ),
    AssistantProfile(
      id: AssistantId.jarvis,
      name: 'JARVIS AI',
      shortName: 'JARVIS',
      role: 'Advanced Voice Assistant',
      tagline: 'Electric acoustic precision & command',
      description:
          'Engineered around responsive voice interaction aesthetics, live waveform visuals, and fast system workflows in electric blue.',
      primaryColor: HaibulColors.brightAzure,
      secondaryColor: HaibulColors.electricBlue,
      highlightColor: Color(0xFFBAE6FD),
      capabilities: ['Voice UI', 'Briefings', 'Workflows'],
      samplePrompts: [
        'Prepare a crisp daily status briefing',
        'Outline steps to automate a release checklist',
        'List key reminders before my next meeting',
      ],
    ),
    AssistantProfile(
      id: AssistantId.ultron,
      name: 'ULTRON AI',
      shortName: 'ULTRON',
      role: 'Advanced Intelligence',
      tagline: 'Deep analysis & strategic architecture',
      description:
          'High-contrast crimson and obsidian intelligence space built for technical debugging, systems reasoning, and rigorous trade-off reviews.',
      primaryColor: HaibulColors.crimson,
      secondaryColor: HaibulColors.darkCrimson,
      highlightColor: HaibulColors.coralGlow,
      capabilities: ['Architecture', 'Analysis', 'Debugging'],
      samplePrompts: [
        'Compare two state management strategies for scale',
        'Review potential bottlenecks in a Flutter animation',
        'Break down a complex bug investigation checklist',
      ],
    ),
    AssistantProfile(
      id: AssistantId.haibul,
      name: 'HAIBUL AI',
      shortName: 'HAIBUL',
      role: 'Main Personal AI',
      tagline: 'Your flagship unified AI universe',
      description:
          'The central command intelligence uniting every mode of your personal operating system inside a signature blue-and-violet prism core.',
      primaryColor: HaibulColors.electricBlue,
      secondaryColor: HaibulColors.violet,
      highlightColor: HaibulColors.iceBlue,
      capabilities: ['Core OS', 'Reasoning', 'Creative'],
      samplePrompts: [
        'Map out my goals for this quarter',
        'Help me brainstorm a futuristic app feature',
        'Organize my workspace notes into action items',
      ],
      isFlagship: true,
    ),
  ];

  static AssistantProfile byId(AssistantId id) =>
      all.firstWhere((profile) => profile.id == id);
}
