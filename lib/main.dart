import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'screens/app_shell.dart';
import 'screens/startup_splash_screen.dart';
import 'state/app_state.dart';
import 'theme/haibul_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const HaibulAiApp());
}

class HaibulAiApp extends StatefulWidget {
  const HaibulAiApp({
    super.key,
    this.skipSplash = false,
  });

  /// Allows focused widget tests to jump straight to the Home dashboard.
  final bool skipSplash;

  @override
  State<HaibulAiApp> createState() => _HaibulAiAppState();
}

class _HaibulAiAppState extends State<HaibulAiApp> {
  final HaibulAppState _appState = HaibulAppState();
  late final Future<void> _initFuture;
  late bool _showSplash;

  @override
  void initState() {
    super.initState();
    _showSplash = !widget.skipSplash;
    _initFuture = _appState.initialize();
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return HaibulScope(
      state: _appState,
      child: MaterialApp(
        title: 'HAIBUL AI',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark,
        theme: HaibulTheme.build(),
        home: AnimatedSwitcher(
          duration: const Duration(milliseconds: 420),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: _showSplash
              ? StartupSplashScreen(
                  key: const ValueKey('startup_splash'),
                  initFuture: _initFuture,
                  onReady: () {
                    if (mounted) setState(() => _showSplash = false);
                  },
                )
              : const AppShell(key: ValueKey('app_shell')),
        ),
      ),
    );
  }
}
