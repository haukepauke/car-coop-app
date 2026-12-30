import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/extensions/string_extensions.dart';
import '../data/api/booking_api.dart';
import '../data/api/car_api.dart';
import '../data/models/api_collection.dart';
import '../data/models/booking.dart';
import '../data/models/car_blackout.dart';

part 'booking_provider.g.dart';

@riverpod
Future<ApiCollection<Booking>> bookings(Ref ref, int carId) async {
  return ref.watch(bookingApiProvider).getBookings(carIri: toIri('cars', carId));
}

@riverpod
Future<List<CarBlackout>> carBlackouts(Ref ref, int carId) async {
  final car = await ref.watch(carApiProvider).getCar(carId);
  return car.calendarBlackouts;
}
