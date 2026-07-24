import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/api_collection.dart';
import '../models/car_handbook.dart';
import 'api_client.dart';

part 'car_handbook_api.g.dart';

@riverpod
CarHandbookApi carHandbookApi(CarHandbookApiRef ref) =>
    CarHandbookApi(ref.watch(dioProvider));

class CarHandbookApi {
  CarHandbookApi(this._dio);

  final Dio _dio;

  Future<ApiCollection<CarHandbook>> getHandbooks({
    required String carIri,
    int page = 1,
    int itemsPerPage = 1,
  }) async {
    final response = await _dio.get<dynamic>(
      '/api/car_handbooks',
      queryParameters: {
        'car': carIri,
        'page': page,
        'itemsPerPage': itemsPerPage,
      },
    );
    return ApiCollection.fromJson(response.data!, CarHandbook.fromJson);
  }

  Future<Uint8List> getAttachment(String url) async {
    final response = await _dio.get<List<int>>(
      url,
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(response.data!);
  }
}
