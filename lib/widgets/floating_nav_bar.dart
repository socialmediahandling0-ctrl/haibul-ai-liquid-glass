import 'package:material_ui/material_ui.dart';
import '../theme/haibul_theme.dart';
import 'liquid_glass.dart';

class NavTabItem {
  const NavTabItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Floating Liquid Glass bottom navigation capsule with smooth sliding glow pill.
class FloatingGlassNavBar extends StatelessWidget {
  const FloatingGlassNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const List<NavTabItem> items = [
    NavTabItem(
      label: 'Home',
      icon: Icons.blur_on_rounded,
      activeIcon: Icons.blur_circular_rounded,
    ),
    NavTabItem(
      label: 'Assistants',
      icon: Icons.grid_view_rounded,
      activeIcon: Icons.hub_rounded,
    ),
    NavTabItem(
      label: 'History',
      icon: Icons.history_rounded,
      activeIcon: Icons.auto_awesome_motion_rounded,
    ),
    NavTabItem(
      label: 'Settings',
      icon: Icons.tune_rounded,
      activeIcon: Icons.settings_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        18,
        0,
        18,
        bottomPadding > 0 ? bottomPadding + 8 : 16,
      ),
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: LiquidGlassContainer(
            borderRadius: 34,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            accentColor: HaibulColors.electricBlue,
            secondaryAccent: HaibulColors.violet,
            surfaceAlpha: 0.11,
            glowIntensity: 0.18,
            child: SizedBox(
              height: 58,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final tabWidth = constraints.maxWidth / items.length;
                  return Stack(
                    children: [
                      // Sliding active glass indicator capsule.
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        left: currentIndex * tabWidth,
                        top: 0,
                        bottom: 0,
                        width: tabWidth,
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 2,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                HaibulColors.electricBlue.withValues(alpha: 0.34),
                                HaibulColors.violet.withValues(alpha: 0.24),
                              ],
                            ),
                            border: Border.all(
                              color: HaibulColors.iceBlue.withValues(alpha: 0.38),
                              width: 0.9,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: HaibulColors.electricBlue
                                    .withValues(alpha: 0.28),
                                blurRadius: 16,
                                spreadRadius: -2,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        children: List.generate(items.length, (i) {
                          final item = items[i];
                          final active = i == currentIndex;
                          return Expanded(
                            child: Semantics(
                              label: item.label,
                              selected: active,
                              button: true,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => onTap(i),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    AnimatedScale(
                                      scale: active ? 1.12 : 1.0,
                                      duration: const Duration(milliseconds: 220),
                                      curve: Curves.easeOutBack,
                                      child: Icon(
                                        active ? item.activeIcon : item.icon,
                                        size: 22,
                                        color: active
                                            ? HaibulColors.frostWhite
                                            : HaibulColors.mutedIce
                                                .withValues(alpha: 0.72),
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    AnimatedDefaultTextStyle(
                                      duration: const Duration(milliseconds: 200),
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: active
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        letterSpacing: active ? 0.3 : 0.1,
                                        color: active
                                            ? HaibulColors.iceBlue
                                            : HaibulColors.mutedIce
                                                .withValues(alpha: 0.68),
                                      ),
                                      child: Text(
                                        item.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
