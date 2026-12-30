import 'package:car_coop_app/core/theme/paper_icons.dart';
import 'package:car_coop_app/data/models/api_collection.dart';
import 'package:car_coop_app/data/models/booking.dart';
import 'package:car_coop_app/data/models/car.dart';
import 'package:car_coop_app/l10n/app_localizations.dart';
import 'package:car_coop_app/presentation/screens/bookings/bookings_screen.dart';
import 'package:car_coop_app/providers/booking_provider.dart';
import 'package:car_coop_app/providers/car_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('blackouts include both dates across month boundaries', () {
    expect(Car.fromJson({'id': 1}).calendarBlackouts, isEmpty);
    final period = Car.fromJson({
      'id': 1,
      'calendarBlackouts': [
        {'startDate': '2027-01-31', 'endDate': '2027-02-02'},
      ],
    }).calendarBlackouts.single;
    expect(period.contains(DateTime.utc(2027, 1, 30)), isFalse);
    expect(period.contains(DateTime.utc(2027, 1, 31)), isTrue);
    expect(period.contains(DateTime.utc(2027, 2)), isTrue);
    expect(period.contains(DateTime.utc(2027, 2, 2)), isTrue);
    expect(period.contains(DateTime.utc(2027, 2, 3)), isFalse);
  });

  testWidgets('a blocked day shows the reason alongside existing bookings', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final now = DateTime.now();
    final day = DateTime.utc(now.year, now.month, 15, 10);
    final date = day.toIso8601String().split('T').first;
    final car = Car.fromJson({
      'id': 1,
      'calendarBlackouts': [
        {'startDate': date, 'endDate': date, 'reason': 'Service'},
      ],
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          selectedCarIdProvider.overrideWith((_) => 1),
          carBlackoutsProvider(
            1,
          ).overrideWith((_) async => car.calendarBlackouts),
          bookingsProvider(1).overrideWith(
            (_) async => ApiCollection(
              members: [
                Booking(
                  id: 2,
                  startTime: day,
                  endTime: day.add(const Duration(hours: 1)),
                  purpose: 'Shopping',
                ),
              ],
              totalItems: 1,
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: BookingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byIcon(PaperIcons.lock), findsOneWidget);
    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();
    expect(find.text('Car unavailable'), findsOneWidget);
    expect(find.text('Service'), findsOneWidget);
    expect(find.text('Shopping'), findsOneWidget);
    await tester.tap(find.text('16'));
    await tester.pumpAndSettle();
    expect(find.text('Car unavailable'), findsNothing);
  });
}
