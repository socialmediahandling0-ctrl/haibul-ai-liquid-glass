import 'package:material_ui/material_ui.dart';
import '../models/orb_state.dart';
import '../state/app_state.dart';
import '../theme/haibul_theme.dart';
import '../widgets/floating_nav_bar.dart';
import '../widgets/space_background.dart';
import 'assistants_screen.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';

/// Root navigation shell hosting the living space background, smooth tab
/// transitions, and floating Liquid Glass bottom navigation bar.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  double _parallaxOffset = 0;

  void _handleScroll(double offset) {
    if ((offset - _parallaxOffset).abs() < 2.0) return;
    setState(() => _parallaxOffset = offset);
  }

  @override
  Widget build(BuildContext context) {
    final state = HaibulScope.of(context);
    final accentTint = switch (state.orbState) {
      OrbState.idle => HaibulColors.electricBlue,
      OrbState.listening => HaibulColors.cyan,
      OrbState.thinking => HaibulColors.violet,
    };

    final activePage = switch (state.tabIndex) {
      0 => HomeScreen(
          key: const ValueKey('tab_home'),
          onScrollOffset: _handleScroll,
          onOpenSettings: () => state.setTab(3),
          onOpenAssistants: () => state.setTab(1),
        ),
      1 => AssistantsScreen(
          key: const ValueKey('tab_assistants'),
          onScrollOffset: _handleScroll,
        ),
      2 => HistoryScreen(
          key: const ValueKey('tab_history'),
          onScrollOffset: _handleScroll,
        ),
      _ => SettingsScreen(
          key: const ValueKey('tab_settings'),
          onScrollOffset: _handleScroll,
        ),
    };

    return Scaffold(
      extendBody: true,
      backgroundColor: HaibulColors.spaceBlack,
      body: SpaceBackground(
        accentTint: accentTint,
        secondaryTint: HaibulColors.violet,
        parallaxOffset: _parallaxOffset,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.018),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: activePage,
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: FloatingGlassNavBar(
                currentIndex: state.tabIndex,
                onTap: (index) {
                  setState(() => _parallaxOffset = 0);
                  state.setTab(index);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
