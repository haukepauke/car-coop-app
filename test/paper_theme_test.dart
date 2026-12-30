import 'package:car_coop_app/core/constants/app_constants.dart';
import 'package:car_coop_app/core/router/app_router.dart';
import 'package:car_coop_app/core/theme/app_theme.dart';
import 'package:car_coop_app/core/theme/paper_icons.dart';
import 'package:car_coop_app/data/models/api_collection.dart';
import 'package:car_coop_app/data/models/booking.dart';
import 'package:car_coop_app/data/models/car.dart';
import 'package:car_coop_app/data/models/car_handbook.dart';
import 'package:car_coop_app/data/models/trip.dart';
import 'package:car_coop_app/data/models/user.dart';
import 'package:car_coop_app/main.dart';
import 'package:car_coop_app/providers/auth_provider.dart';
import 'package:car_coop_app/providers/booking_provider.dart';
import 'package:car_coop_app/providers/car_handbook_provider.dart';
import 'package:car_coop_app/providers/car_provider.dart';
import 'package:car_coop_app/providers/settings_provider.dart';
import 'package:car_coop_app/providers/trip_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SignedIn extends AuthNotifier {
  @override
  Future<User?> build() async => const User(id: 1, name: 'Sam', email: 'sam@example.org');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    for (final family in [
      'OpenSans',
      'OpenSansExtended',
      'Fraunces',
      'FrauncesExtended',
      'FontAwesomeSolid',
    ]) {
      final loader = FontLoader(family);
      final weights = family.startsWith('OpenSans')
          ? ['-400', '-700']
          : family.startsWith('Fraunces')
          ? ['-900']
          : [''];
      for (final weight in weights) {
        loader.addFont(rootBundle.load('assets/fonts/$family$weight.ttf'));
      }
      await loader.load();
    }
  });

  for (final dark in [false, true]) {
    testWidgets('Paper dashboard and booking calendar on a compact phone (dark: $dark)', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 700);
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({
        AppConstants.selectedCarIdKey: 1,
        AppConstants.apiUrlKey: 'https://example.org',
        AppConstants.themeModeKey: dark ? 'dark' : 'light',
        'app_locale': dark ? 'de' : 'en',
      });
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer.test(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authProvider.overrideWith(_SignedIn.new),
          carsProvider.overrideWith(
            (_) async => const ApiCollection<Car>(
              members: [
                Car(
                  id: 1,
                  name: 'Panda',
                  licensePlate: 'B CC 2026',
                  mileage: 28410,
                  avatar: 'camper',
                ),
                Car(id: 2, name: 'Bus', avatar: 'pickup'),
              ],
              totalItems: 2,
            ),
          ),
          carHandbookProvider(1).overrideWith(
            (_) async => CarHandbook(
              id: 1,
              content: 'Handbook',
              createdAt: DateTime(2026),
              updatedAt: DateTime(2026),
            ),
          ),
          tripsProvider(
            1,
          ).overrideWith((_) async => const ApiCollection<Trip>(members: [], totalItems: 0)),
          carBlackoutsProvider(1).overrideWith((_) async => const []),
          bookingsProvider(
            1,
          ).overrideWith((_) async => const ApiCollection<Booking>(members: [], totalItems: 0)),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(container: container, child: const CarCoopApp()),
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      final camper = find.image(const AssetImage('assets/paper/avatar-camper.png'));
      expect(camper, findsOneWidget);
      expect(find.text('Panda'), findsOneWidget);
      final theme = Theme.of(tester.element(find.text('Panda')));
      expect(theme.scaffoldBackgroundColor, dark ? AppTheme.ink : AppTheme.paper);
      expect(theme.textTheme.headlineSmall!.fontFamily, 'Fraunces');
      expect(theme.textTheme.bodyMedium!.fontFamily, 'OpenSans');
      final menu = find.image(const AssetImage('assets/paper/menu.png'));
      final quickActions = find.image(const AssetImage('assets/paper/quick-actions.png'));
      expect(menu, findsOneWidget);
      final router = container.read(appRouterProvider);
      final settings = find.image(const AssetImage('assets/paper/settings.png'));
      final handbook = find.image(const AssetImage('assets/paper/handbook.png'));
      await tester.tap(menu);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: find.byType(PopupMenuItem<String>), matching: handbook),
        findsOneWidget,
      );
      await tester.tap(settings);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, '/settings');
      expect(quickActions, findsOneWidget);
      await tester.tap(find.byIcon(PaperIcons.arrowLeft));
      await tester.pumpAndSettle();
      expect(menu, findsOneWidget);
      router.go('/trips');
      await tester.pumpAndSettle();
      expect(camper, findsOneWidget);
      expect(settings, findsOneWidget);
      expect(handbook, findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(6));
      await tester.tap(find.byType(NavigationDestination).last);
      await tester.pumpAndSettle();
      expect(find.byIcon(PaperIcons.chevronLeft), findsOneWidget);
      expect(camper, findsOneWidget);
      await tester.tap(quickActions);
      await tester.pumpAndSettle();
      expect(menu, findsOneWidget);
      router.go('/settings');
      await tester.pumpAndSettle();
      expect(camper, findsOneWidget);
      router.go('/cars');
      await tester.pumpAndSettle();
      expect(camper, findsOneWidget);
      expect(find.image(const AssetImage('assets/paper/avatar-pickup.png')), findsOneWidget);
    });
  }
}
