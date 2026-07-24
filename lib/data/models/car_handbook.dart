import 'package:json_annotation/json_annotation.dart';

part 'car_handbook.g.dart';

@JsonSerializable()
class CarHandbook {
  const CarHandbook({
    required this.id,
    this.car,
    required this.content,
    this.photos = const [],
    this.attachmentUrls = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  @JsonKey(fromJson: _carIriFromJson)
  final String? car;
  final String content;
  final List<String> photos;
  final List<String> attachmentUrls;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory CarHandbook.fromJson(Map<String, dynamic> json) =>
      _$CarHandbookFromJson(json);
  Map<String, dynamic> toJson() => _$CarHandbookToJson(this);
}

String? _carIriFromJson(Object? value) {
  if (value is String) return value;
  if (value is Map<String, dynamic>) {
    return value['@id'] as String?;
  }
  return null;
}
