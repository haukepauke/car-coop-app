import 'package:car_coop_app/core/constants/app_constants.dart';
import 'package:car_coop_app/main.dart';
import 'package:car_coop_app/presentation/screens/auth/first_setup_screen.dart';
import 'package:car_coop_app/presentation/screens/auth/login_screen.dart';
import 'package:car_coop_app/presentation/widgets/paper_splash.dart';
import 'package:car_coop_app/providers/settings_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> startApp(WidgetTester tester, Map<String, Object> values) async {
    SharedPreferences.setMockInitialValues(values);
    FlutterSecureStorage.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const CarCoopApp(),
      ),
    );
    expect(find.byType(PaperSplash), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byType(PaperSplash), findsNothing);
  }

  testWidgets('Android expands the Berlin launch artwork', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    final context = tester.element(find.byType(ScaffoldMessenger));
    await tester.runAsync(() async {
      await precacheImage(PaperSplash.artwork, context);
    });
    await tester.pumpWidget(
      const MaterialApp(home: PaperLaunch(expand: true, child: Text('Ready'))),
    );
    await tester.pump();
    expect(find.text('Car Coop', findRichText: true), findsOneWidget);
    final city = find.image(PaperSplash.artwork);
    double imageWidth() =>
        (tester.getTopRight(city) - tester.getTopLeft(city)).distance;
    final width = imageWidth();
    expect(width, closeTo(188, 2));
    await tester.pump(const Duration(milliseconds: 600));
    expect(imageWidth(), closeTo(360, 1));
    expect(find.text('Car Coop', findRichText: true), findsOneWidget);
    final splash = find.byType(PaperSplash);
    expect(tester.widget<PaperSplash>(splash).progress, 1);
    await tester.pump(const Duration(milliseconds: 4999));
    final fade = find.ancestor(
      of: splash,
      matching: find.byType(AnimatedOpacity),
    );
    expect(tester.widget<AnimatedOpacity>(fade).opacity, 1);
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.widget<AnimatedOpacity>(fade).opacity, 0);
    await tester.pumpAndSettle();
    expect(find.byType(PaperSplash), findsNothing);
    expect(find.text('Ready'), findsOneWidget);
  });

  testWidgets('reduced motion skips expansion and fade in landscape', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));
    final context = tester.element(find.byType(ScaffoldMessenger));
    await tester.runAsync(() => precacheImage(PaperSplash.artwork, context));
    await tester.pumpWidget(
      const MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: PaperLaunch(expand: true, child: Text('Ready')),
        ),
      ),
    );
    await tester.pump();
    expect(tester.widget<PaperSplash>(find.byType(PaperSplash)).progress, 1);
    expect(tester.getSize(find.byType(ClipRRect)), const Size(450, 600));
    expect(find.text('Car Coop', findRichText: true), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    expect(find.byType(PaperSplash), findsNothing);
  });

  testWidgets('first launch opens server setup', (tester) async {
    await startApp(tester, {});
    expect(find.byType(FirstSetupScreen), findsOneWidget);
  });

  testWidgets('configured server without a session opens login', (
    tester,
  ) async {
    await startApp(tester, {AppConstants.apiUrlKey: 'https://example.org'});
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
