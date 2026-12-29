import 'dart:io';

import 'package:car_coop_app/data/models/api_collection.dart';
import 'package:car_coop_app/data/models/car.dart';
import 'package:car_coop_app/data/models/parking_location.dart';
import 'package:car_coop_app/l10n/app_localizations.dart';
import 'package:car_coop_app/presentation/screens/parking/parking_screen.dart';
import 'package:car_coop_app/providers/car_provider.dart';
import 'package:car_coop_app/providers/parking_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('parking map identifies Car Coop, loads only visible tiles and credits OSM', (
    tester,
  ) async {
    final directory = Directory.systemTemp.createTempSync('parking-map-test-');
    final cache = await tester.runAsync(
      () async => BuiltInMapCachingProvider.getOrCreateInstance(cacheDirectory: directory.path),
    );
    addTearDown(() async {
      await cache!.destroy();
      await directory.delete(recursive: true);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          selectedCarProvider.overrideWithValue(const Car(id: 1, avatar: 'wagon')),
          selectedCarIdProvider.overrideWith((ref) => 1),
          parkingLocationsProvider(1).overrideWith(
            (_) async => ApiCollection(
              members: [
                ParkingLocation(id: 1, latitude: 51.5, longitude: 10, parkedAt: DateTime(2026)),
              ],
              totalItems: 1,
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ParkingScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.image(const AssetImage('assets/paper/avatar-wagon.png')), findsOneWidget);
    final layer = tester.widget<TileLayer>(find.byType(TileLayer));
    expect(layer.urlTemplate, 'https://tile.openstreetmap.org/{z}/{x}/{y}.png');
    expect(layer.panBuffer, 0);
    expect(layer.tileProvider, isA<NetworkTileProvider>());
    expect(layer.tileProvider.headers, {
      'User-Agent': 'CarCoop (net.carcoop.app; +https://car-coop.net)',
    });
    expect(find.text('© OpenStreetMap contributors', findRichText: true), findsOneWidget);
    expect(tester.widget<MarkerLayer>(find.byType(MarkerLayer)).markers, hasLength(1));
  });
}
