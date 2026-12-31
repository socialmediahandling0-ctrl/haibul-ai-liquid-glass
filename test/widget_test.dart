import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:haibul_ai/main.dart';

void main() {
  Future<void> pumpFrames(WidgetTester tester, [int count = 5]) async {
    for (var i = 0; i < count; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
  }

  testWidgets('Home dashboard renders hero, orb, 4 assistants, and nav bar',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const HaibulAiApp(skipSplash: true));
    await pumpFrames(tester);

    expect(find.text("Hello, I'm Haibul."), findsOneWidget);
    expect(find.text('Your Personal AI Universe.'), findsOneWidget);
    expect(find.text('ONLINE'), findsOneWidget);
    expect(find.text('MAYA AI'), findsOneWidget);
    expect(find.text('JARVIS AI'), findsOneWidget);
    expect(find.text('ULTRON AI'), findsOneWidget);
    expect(find.text('HAIBUL AI'), findsWidgets);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Assistants'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });

  testWidgets('Orb state cycles through Idle, Listening, and Thinking',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const HaibulAiApp(skipSplash: true));
    await pumpFrames(tester);

    expect(find.textContaining('Core standing by'), findsOneWidget);

    await tester.tap(find.text('Tap to Speak'));
    await pumpFrames(tester);
    expect(find.text('Listening Visual'), findsOneWidget);
    expect(find.textContaining('Voice visual active'), findsOneWidget);

    await tester.tap(find.text('Thinking'));
    await pumpFrames(tester);
    expect(find.textContaining('Neural cycle visual'), findsOneWidget);

    await tester.tap(find.text('Idle'));
    await pumpFrames(tester);
    expect(find.textContaining('Core standing by'), findsOneWidget);
  });

  testWidgets('Assistant cards open dedicated chat screens without fake replies',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const HaibulAiApp(skipSplash: true));
    await pumpFrames(tester);

    // Ensure MAYA AI card is scrolled into view and open it.
    await tester.ensureVisible(find.text('MAYA AI'));
    await pumpFrames(tester);
    await tester.tap(find.text('MAYA AI'));
    await pumpFrames(tester, 10);

    expect(find.text('LOCAL'), findsOneWidget);
    expect(
      find.textContaining('AI backend not connected'),
      findsOneWidget,
    );

    // Compose and submit a real draft prompt.
    await tester.enterText(
      find.byType(TextField),
      'Organize my morning deep work schedule',
    );
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await pumpFrames(tester, 8);

    expect(find.text('Organize my morning deep work schedule'), findsOneWidget);
    expect(
      find.textContaining('Draft saved in local session history'),
      findsOneWidget,
    );

    // Navigate back and confirm it appears in History.
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await pumpFrames(tester, 10);

    await tester.tap(find.text('History'));
    await pumpFrames(tester, 8);

    expect(find.text('Organize my morning deep work schedule'), findsOneWidget);
  });

  testWidgets('Navigation tabs and Settings toggles work cleanly',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const HaibulAiApp(skipSplash: true));
    await pumpFrames(tester);

    await tester.tap(find.text('Assistants'));
    await pumpFrames(tester, 8);
    expect(find.text('AI Universe Assistants'), findsOneWidget);

    await tester.tap(find.text('History'));
    await pumpFrames(tester, 8);
    expect(find.text('No Sessions Yet'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await pumpFrames(tester, 8);
    expect(find.text('Provider Not Connected'), findsOneWidget);
    expect(find.text('Performance Mode'), findsOneWidget);
  });

  testWidgets('No layout overflow on compact phone (360x780) and wide web (1280x800)',
      (WidgetTester tester) async {
    for (final size in const [Size(360, 780), Size(1280, 800)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(const HaibulAiApp(skipSplash: true));
      await pumpFrames(tester, 6);
      expect(tester.takeException(), isNull, reason: 'Overflow at $size');
    }
    tester.view.reset();
  });

  testWidgets('Settings opens Account, Subscription Plans, and Voice screens',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const HaibulAiApp(skipSplash: true));
    await pumpFrames(tester);

    await tester.tap(find.text('Settings'));
    await pumpFrames(tester, 8);

    await tester.tap(find.text('Account & Privacy'));
    await pumpFrames(tester, 8);
    expect(find.text('Auth Backend Not Configured'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await pumpFrames(tester, 8);

    await tester.tap(find.text('Subscription Plans'));
    await pumpFrames(tester, 8);
    expect(find.text('Play Billing Setup Required'), findsOneWidget);
    expect(find.text('FREE'), findsOneWidget);
    expect(find.text('PRO'), findsOneWidget);
    await tester.dragUntilVisible(
      find.text('PREMIUM'),
      find.byType(ListView).first,
      const Offset(0, -300),
    );
    expect(find.text('PREMIUM'), findsOneWidget);
    Navigator.of(tester.element(find.text('PREMIUM'))).pop();
    await pumpFrames(tester, 8);

    await tester.tap(find.text('Language & Voice'));
    await pumpFrames(tester, 8);
    expect(find.textContaining('Microphone Permission:'), findsOneWidget);
  });

  testWidgets('StartupSplashScreen animates logo, holds during init, then enters Home',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const HaibulAiApp());
    await tester.pump(const Duration(milliseconds: 120));

    expect(find.text('HAIBUL AI'), findsOneWidget);
    expect(find.text('SPATIAL AI OS'), findsOneWidget);
    expect(find.textContaining('Waking Spatial Core'), findsOneWidget);
    expect(find.text("Hello, I'm Haibul."), findsNothing);
    expect(tester.takeException(), isNull);

    // Advance past minimum splash hold + exit/switch transition.
    for (var i = 0; i < 65; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text("Hello, I'm Haibul."), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
