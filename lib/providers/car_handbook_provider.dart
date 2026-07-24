import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'dart:typed_data';

import '../core/extensions/string_extensions.dart';
import '../data/api/car_handbook_api.dart';
import '../data/models/car_handbook.dart';

part 'car_handbook_provider.g.dart';

@riverpod
Future<CarHandbook?> carHandbook(CarHandbookRef ref, int carId) async {
  final collection = await ref.watch(carHandbookApiProvider).getHandbooks(
        carIri: toIri('cars', carId),
      );
  return collection.members.firstOrNull;
}

@riverpod
Future<Uint8List> carHandbookAttachment(
  CarHandbookAttachmentRef ref,
  String url,
) {
  return ref.watch(carHandbookApiProvider).getAttachment(url);
}
