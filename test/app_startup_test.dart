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

  for (final launch in LaunchArt.values) {
    testWidgets('Android expands the ${launch.name} launch artwork', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: SizedBox()));
      final context = tester.element(find.byType(ScaffoldMessenger));
      await tester.runAsync(() async {
        await precacheImage(const AssetImage('assets/paper/tuktuk-city.webp'), context);
        await precacheImage(const AssetImage('assets/paper/pigeon-envelope.png'), context);
      });
      await tester.pumpWidget(
        MaterialApp(
          home: PaperLaunch(launch: launch, child: const Text('Ready')),
        ),
      );
      await tester.pump();
      final city = find.image(const AssetImage('assets/paper/tuktuk-city.webp'));
      double imageWidth() => (tester.getTopRight(city) - tester.getTopLeft(city)).distance;
      final width = imageWidth();
      expect(width, closeTo(launch == LaunchArt.postcard ? 129 : 241, 2));
      await tester.pump(const Duration(milliseconds: 600));
      expect(imageWidth(), greaterThan(width));
      final splash = find.byType(PaperSplash);
      expect(tester.widget<PaperSplash>(splash).progress, 1);
      await tester.pump(const Duration(milliseconds: 4999));
      final fade = find.ancestor(of: splash, matching: find.byType(AnimatedOpacity));
      expect(tester.widget<AnimatedOpacity>(fade).opacity, 1);
      await tester.pump(const Duration(milliseconds: 1));
      expect(tester.widget<AnimatedOpacity>(fade).opacity, 0);
      await tester.pumpAndSettle();
      expect(find.byType(PaperSplash), findsNothing);
      expect(find.text('Ready'), findsOneWidget);
    });
  }

  testWidgets('first launch opens server setup', (tester) async {
    await startApp(tester, {});
    expect(find.byType(FirstSetupScreen), findsOneWidget);
  });

  testWidgets('configured server without a session opens login', (tester) async {
    await startApp(tester, {AppConstants.apiUrlKey: 'https://example.org'});
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
