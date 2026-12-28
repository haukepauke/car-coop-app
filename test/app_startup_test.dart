import 'package:car_coop_app/core/constants/app_constants.dart';
import 'package:car_coop_app/main.dart';
import 'package:car_coop_app/presentation/screens/auth/first_setup_screen.dart';
import 'package:car_coop_app/presentation/screens/auth/login_screen.dart';
import 'package:car_coop_app/providers/settings_provider.dart';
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
    await tester.pumpAndSettle();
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
