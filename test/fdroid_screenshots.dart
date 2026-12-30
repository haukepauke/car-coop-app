// Run explicitly with flutter test test/fdroid_screenshots.dart.
// The gallery is written to build/fdroid-proposal, outside the live Fastlane metadata.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:car_coop_app/core/constants/app_constants.dart';
import 'package:car_coop_app/core/router/app_router.dart';
import 'package:car_coop_app/data/api/message_api.dart';
import 'package:car_coop_app/data/models/api_collection.dart';
import 'package:car_coop_app/data/models/booking.dart';
import 'package:car_coop_app/data/models/car.dart';
import 'package:car_coop_app/data/models/car_handbook.dart';
import 'package:car_coop_app/data/models/expense.dart';
import 'package:car_coop_app/data/models/message.dart';
import 'package:car_coop_app/data/models/trip.dart';
import 'package:car_coop_app/data/models/user.dart';
import 'package:car_coop_app/data/models/user_ref.dart';
import 'package:car_coop_app/main.dart';
import 'package:car_coop_app/providers/auth_provider.dart';
import 'package:car_coop_app/providers/booking_provider.dart';
import 'package:car_coop_app/providers/car_handbook_provider.dart';
import 'package:car_coop_app/providers/car_provider.dart';
import 'package:car_coop_app/providers/expense_provider.dart';
import 'package:car_coop_app/providers/settings_provider.dart';
import 'package:car_coop_app/providers/trip_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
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

  // Render the actual application routes with fictional, offline data.
  for (final locale in ['en-US', 'de-DE']) {
    testWidgets('F-Droid gallery $locale', (tester) async {
      WidgetsApp.debugAllowBannerOverride = false;
      addTearDown(() => WidgetsApp.debugAllowBannerOverride = true);
      tester.view.devicePixelRatio = 2.5;
      tester.view.physicalSize = const Size(1080, 2160);
      addTearDown(tester.view.reset);
      final de = locale.startsWith('de');
      String tr(String en, String german) => de ? german : en;
      final language = locale.substring(0, 2);
      Intl.defaultLocale = language;
      addTearDown(() => Intl.defaultLocale = null);
      SharedPreferences.setMockInitialValues({
        AppConstants.selectedCarIdKey: 1,
        AppConstants.apiUrlKey: 'https://example.org',
        'app_locale': language,
      });
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      DateTime when(int day, int hour) => DateTime(now.year, now.month, day, hour);
      const members = [
        UserRef(id: 1, name: 'Sam', color: '#08665e'),
        UserRef(id: 2, name: 'Mira', color: '#b71e4b'),
        UserRef(id: 3, name: 'Leo', color: '#76516b'),
      ];
      final trips = [
        tr('A day at the lake', 'Ausflug zum See'),
        tr('Farmers’ market', 'Wochenmarkt'),
        tr('Picking up a bookshelf', 'Bücherregal abholen'),
      ];
      final mileage = [28410, 28344, 28330, 28308];
      final bills = [
        (tr('Fuel', 'Tanken'), 48.20),
        (tr('Car wash', 'Autowäsche'), 9.50),
        (tr('Wiper blades', 'Wischerblätter'), 21.90),
        (tr('Parking permit', 'Parkausweis'), 30.00),
        (tr('Fuel', 'Tanken'), 51.24),
        (tr('Oil change', 'Ölwechsel'), 86.00),
      ];
      final notes = [
        tr(
          'Please put the keys back in the blue box after each trip. Thanks!',
          'Legt die Schlüssel nach jeder Fahrt zurück in die blaue Box. Danke!',
        ),
        tr(
          'Back from the lake. The tank is full and the car is parked by the library.',
          'Zurück vom See. Der Tank ist voll und das Auto steht an der Bibliothek.',
        ),
        tr(
          'Has anyone seen my green scarf? I left it on the back seat.',
          'Hat jemand meinen grünen Schal gesehen? Er lag auf der Rückbank.',
        ),
        tr(
          'I put the picnic blanket back in the boot. Enjoy the lake!',
          'Die Picknickdecke liegt wieder im Kofferraum. Viel Spaß am See!',
        ),
      ];
      final handbook = tr(
        '## Getting the keys\n\nPick up the keys from the blue box in the courtyard. The small silver key opens the garage.\n\n## Before you leave\n\n- Check the mileage in the logbook.\n- Look for new scratches.\n- Check that the parking permit is in the glove box.\n\n## Bringing the car back\n\nPark near the library and save the location in Car Coop.\n\n> If the tank is below a quarter, please fill up and record the expense.',
        '## Schlüssel abholen\n\nDie Schlüssel liegen in der blauen Box im Hof. Der kleine silberne Schlüssel öffnet die Garage.\n\n## Vor der Fahrt\n\n- Kilometerstand im Fahrtenbuch prüfen.\n- Auf neue Kratzer achten.\n- Nachsehen, ob der Parkausweis im Handschuhfach liegt.\n\n## Auto zurückbringen\n\nParke in der Nähe der Bibliothek und speichere den Standort in Car Coop.\n\n> Ist der Tank weniger als ein Viertel voll, tanke bitte und trage die Ausgabe ein.',
      );
      ApiCollection<T> collection<T>(List<T> rows) =>
          ApiCollection(members: rows, totalItems: rows.length);
      final container = ProviderContainer.test(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authProvider.overrideWith(_SignedIn.new),
          carsProvider.overrideWith(
            (_) async => collection([
              const Car(
                id: 1,
                name: 'Panda',
                licensePlate: 'B CC 2026',
                avatar: 'bubble-car',
                mileage: 28410,
                members: members,
              ),
            ]),
          ),
          carHandbookProvider(1).overrideWith(
            (_) async => CarHandbook(
              id: 1,
              content: handbook,
              createdAt: when(-36, 10),
              updatedAt: when(-8, 14),
            ),
          ),
          carBlackoutsProvider(1).overrideWith((_) async => const []),
          bookingsProvider(1).overrideWith(
            (_) async => collection([
              for (final day in [3, 6, 9, 12, 16, 19, 21, 24, 27])
                Booking(
                  id: day,
                  user: members[day % 3],
                  startTime: when(day, 9),
                  endTime: when(day, 13),
                  purpose: tr('Farmers’ market', 'Wochenmarkt'),
                ),
              Booking(
                id: 40,
                user: members[1],
                startTime: when(12, 15),
                endTime: when(12, 19),
                purpose: tr('Band practice', 'Bandprobe'),
              ),
            ]),
          ),
          tripsProvider(1).overrideWith(
            (_) async => collection([
              for (var i = 0; i < trips.length; i++)
                Trip(
                  id: i,
                  startTime: when(-1 - 2 * i, 9),
                  endTime: when(-1 - 2 * i, i == 0 ? 17 : 11),
                  users: [members[(i + 1) % 3]],
                  startMileage: mileage[i + 1],
                  endMileage: mileage[i],
                  costs: (mileage[i] - mileage[i + 1]) * .25,
                  purpose: trips[i],
                ),
            ]),
          ),
          expensesProvider(1).overrideWith(
            (_) async => collection([
              for (var i = 0; i < bills.length; i++)
                Expense(
                  id: i,
                  user: members[(i + 1) % 3],
                  date: when(-1 - 6 * i, 15),
                  category: 'other',
                  name: bills[i].$1,
                  amount: bills[i].$2,
                ),
            ]),
          ),
          messageApiProvider.overrideWithValue(
            _Board(
              collection([
                for (var i = 0; i < notes.length; i++)
                  Message(
                    id: i,
                    author: members[i % 3],
                    content: notes[i],
                    createdAt: when(i == 0 ? -12 : -1, 19 - 3 * i),
                    isSticky: i == 0,
                  ),
              ]),
            ),
          ),
        ],
      );
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: UncontrolledProviderScope(container: container, child: const CarCoopApp()),
        ),
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      final router = container.read(appRouterProvider);
      final folder = Directory(
        'build/fdroid-proposal/fastlane/metadata/android/$locale/images/phoneScreenshots',
      )..createSync(recursive: true);
      var index = 0;
      for (final route in [
        '/quick-actions',
        '/bookings',
        '/trips',
        '/expenses',
        '/messages',
        '/handbook',
      ]) {
        if (route == '/messages') container.read(themeModeProvider.notifier).state = ThemeMode.dark;
        router.go(route);
        await tester.pumpAndSettle();
        if (route == '/bookings') {
          await tester.tap(find.text('12').first);
          await tester.pumpAndSettle();
        }
        await tester.runAsync(() async {
          for (final element in find.byType(Image).evaluate()) {
            await precacheImage((element.widget as Image).image, element);
          }
        });
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          final image = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary)
              .toImage(pixelRatio: 2.5);
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          File('${folder.path}/${++index}.png').writeAsBytesSync(data!.buffer.asUint8List());
          image.dispose();
        });
      }
    });
  }
}

class _Board extends MessageApi {
  _Board(this.items) : super(Dio());
  final ApiCollection<Message> items;
  @override
  Future<ApiCollection<Message>> getMessages({
    required String carIri,
    int page = 1,
    int itemsPerPage = 10,
  }) async => items;
}
