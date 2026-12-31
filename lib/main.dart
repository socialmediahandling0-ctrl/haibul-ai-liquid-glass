import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'screens/app_shell.dart';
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
  const HaibulAiApp({super.key});

  @override
  State<HaibulAiApp> createState() => _HaibulAiAppState();
}

class _HaibulAiAppState extends State<HaibulAiApp> {
  final HaibulAppState _appState = HaibulAppState();

  @override
  void initState() {
    super.initState();
    _appState.initialize();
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
        home: const AppShell(),
      ),
    );
  }
}
