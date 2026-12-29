import 'package:cached_network_image/cached_network_image.dart';
import 'package:car_coop_app/data/models/api_collection.dart';
import 'package:car_coop_app/data/models/car.dart';
import 'package:car_coop_app/l10n/app_localizations.dart';
import 'package:car_coop_app/presentation/screens/cars/quick_actions_screen.dart';
import 'package:car_coop_app/providers/car_handbook_provider.dart';
import 'package:car_coop_app/providers/car_provider.dart';
import 'package:car_coop_app/providers/settings_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> start(WidgetTester tester, Map<String, dynamic> fields) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          selectedCarIdProvider.overrideWith((ref) => null),
          selectedCarProvider.overrideWith((ref) => Car.fromJson({'id': 5, ...fields})),
          apiUrlProvider.overrideWith((ref) => 'https://example.org'),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: QuickActionsScreen(),
        ),
      ),
    );
  }

  testWidgets('refresh loads the selected car image after a website change', (tester) async {
    var avatar = 'wagon';
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          selectedCarIdProvider.overrideWith((ref) => 5),
          carHandbookProvider(5).overrideWith((_) async => null),
          carsProvider.overrideWith(
            (_) async => ApiCollection.fromJson({
              'member': [
                {'id': 4, 'avatar': 'camper'},
                {'id': 5, 'avatar': avatar},
              ],
              'totalItems': 2,
            }, Car.fromJson),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: QuickActionsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final wagon = find.image(const AssetImage('assets/paper/avatar-wagon.png'));
    expect(wagon, findsOneWidget);
    avatar = 'cargo-bike';
    await tester.drag(find.byType(ListView), const Offset(0, 400));
    await tester.pumpAndSettle();
    expect(wagon, findsNothing);
    expect(find.image(const AssetImage('assets/paper/avatar-cargo-bike.png')), findsOneWidget);
  });

  testWidgets('Quickstart uses the selected website avatar', (tester) async {
    await start(tester, {'avatar': 'camper'});
    expect(find.image(const AssetImage('assets/paper/avatar-camper.png')), findsOneWidget);
  });

  testWidgets('Quickstart uses uploaded photos on older servers', (tester) async {
    await start(tester, {'profilePicturePath': 'van.jpg'});
    final image = tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage));
    expect(image.imageUrl, 'https://example.org/uploads/cars/van.jpg');
  });

  testWidgets('Quickstart falls back for unknown avatars', (tester) async {
    await start(tester, {'avatar': 'unknown'});
    expect(find.image(const AssetImage('assets/paper/tuktuk.png')), findsOneWidget);
  });
}
