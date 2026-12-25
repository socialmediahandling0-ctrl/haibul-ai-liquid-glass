import 'package:material_ui/material_ui.dart';
import '../models/assistant_profile.dart';
import '../state/app_state.dart';
import '../theme/haibul_theme.dart';
import '../utils/spatial_route.dart';
import '../widgets/assistant_visuals.dart';
import '../widgets/liquid_glass.dart';
import 'assistant_chat_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, required this.onScrollOffset});

  final ValueChanged<double> onScrollOffset;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  AssistantId? _filter;
  String _query = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _confirmClear(BuildContext context, HaibulAppState state) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        child: LiquidGlassContainer(
          borderRadius: 24,
          padding: const EdgeInsets.all(20),
          accentColor: HaibulColors.crimson,
          secondaryAccent: HaibulColors.violet,
          surfaceAlpha: 0.14,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Clear local history?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: HaibulColors.frostWhite,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'This removes all draft messages saved during this session.',
                style: TextStyle(fontSize: 13.5, color: HaibulColors.mutedIce),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          HaibulColors.crimson.withValues(alpha: 0.85),
                    ),
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                    child: const Text('Clear'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed == true) state.clearHistory();
  }

  @override
  Widget build(BuildContext context) {
    final state = HaibulScope.of(context);
    final drafts = state.userDraftEntries.where((entry) {
      if (_filter != null && entry.assistantId != _filter) return false;
      if (_query.isNotEmpty &&
          !entry.text.toLowerCase().contains(_query.toLowerCase())) {
        return false;
      }
      return true;
    }).toList().reversed.toList();

    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.axis == Axis.vertical) widget.onScrollOffset(n.metrics.pixels);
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
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'SESSION ARCHIVE',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.6,
                              color: HaibulColors.iceBlue,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Local History',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ],
                      ),
                    ),
                    if (state.userDraftEntries.isNotEmpty)
                      GlassIconButton(
                        icon: Icons.delete_outline_rounded,
                        tooltip: 'Clear history',
                        accentColor: HaibulColors.crimson,
                        iconColor: HaibulColors.coralGlow,
                        onTap: () => _confirmClear(context, state),
                      ),
                  ],
                ),
                const SizedBox(height: 16),

                // Search bar
                LiquidGlassContainer(
                  borderRadius: 20,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  surfaceAlpha: 0.08,
                  glowIntensity: 0.08,
                  child: Row(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        size: 19,
                        color: HaibulColors.iceBlue.withValues(alpha: 0.75),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (v) => setState(() => _query = v.trim()),
                          style: const TextStyle(
                            fontSize: 14,
                            color: HaibulColors.frostWhite,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'Search local draft prompts...',
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      if (_query.isNotEmpty)
                        IconButton(
                          icon: const Icon(Icons.close_rounded, size: 17),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // Assistant Filter Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterChip(
                        label: 'All',
                        selected: _filter == null,
                        accent: HaibulColors.iceBlue,
                        onTap: () => setState(() => _filter = null),
                      ),
                      ...AssistantProfile.all.map(
                        (profile) => Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: _FilterChip(
                            label: profile.shortName,
                            selected: _filter == profile.id,
                            accent: profile.primaryColor,
                            onTap: () => setState(() => _filter = profile.id),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),

                if (drafts.isEmpty)
                  LiquidGlassContainer(
                    borderRadius: 28,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 42,
                    ),
                    surfaceAlpha: 0.08,
                    glowIntensity: 0.12,
                    child: Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                HaibulColors.electricBlue.withValues(alpha: 0.25),
                                HaibulColors.violet.withValues(alpha: 0.22),
                              ],
                            ),
                            border: Border.all(
                              color:
                                  HaibulColors.iceBlue.withValues(alpha: 0.35),
                            ),
                          ),
                          child: const Icon(
                            Icons.auto_awesome_motion_rounded,
                            size: 28,
                            color: HaibulColors.iceBlue,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _query.isNotEmpty || _filter != null
                              ? 'No Matching Drafts'
                              : 'No Sessions Yet',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: HaibulColors.frostWhite,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Prompts you compose inside any assistant screen are stored here locally. No synthetic or fake conversations are shown.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.45,
                            color: HaibulColors.mutedIce,
                          ),
                        ),
                        const SizedBox(height: 20),
                        LiquidPressScale(
                          onTap: () {
                            Navigator.of(context).push(
                              buildSpatialRoute<void>(
                                AssistantChatScreen(
                                  profile:
                                      AssistantProfile.byId(AssistantId.haibul),
                                ),
                              ),
                            );
                          },
                          child: LiquidGlassContainer(
                            borderRadius: 22,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 11,
                            ),
                            accentColor: HaibulColors.electricBlue,
                            secondaryAccent: HaibulColors.violet,
                            surfaceAlpha: 0.14,
                            child: const Text(
                              'Open HAIBUL AI',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: HaibulColors.frostWhite,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...drafts.map((entry) {
                    final profile = AssistantProfile.byId(entry.assistantId);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: LiquidPressScale(
                        onTap: () {
                          Navigator.of(context).push(
                            buildSpatialRoute<void>(
                              AssistantChatScreen(profile: profile),
                            ),
                          );
                        },
                        child: LiquidGlassContainer(
                          borderRadius: 22,
                          padding: const EdgeInsets.all(15),
                          accentColor: profile.primaryColor,
                          secondaryAccent: profile.secondaryColor,
                          surfaceAlpha: 0.085,
                          onTap: () {
                            Navigator.of(context).push(
                              buildSpatialRoute<void>(
                                AssistantChatScreen(profile: profile),
                              ),
                            );
                          },
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AssistantVisualEmblem(profile: profile, size: 38),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          profile.name,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: profile.highlightColor,
                                          ),
                                        ),
                                        const Spacer(),
                                        Text(
                                          _formatTime(entry.timestamp),
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: HaibulColors.mutedIce
                                                .withValues(alpha: 0.72),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      entry.text,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        height: 1.38,
                                        color: HaibulColors.frostWhite,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Local draft • Awaiting backend connection',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: HaibulColors.mutedIce
                                            .withValues(alpha: 0.72),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: selected
              ? accent.withValues(alpha: 0.28)
              : Colors.white.withValues(alpha: 0.05),
          border: Border.all(
            color: selected
                ? accent.withValues(alpha: 0.72)
                : Colors.white.withValues(alpha: 0.14),
            width: 0.9,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? Colors.white : HaibulColors.mutedIce,
          ),
        ),
      ),
    );
  }
}
