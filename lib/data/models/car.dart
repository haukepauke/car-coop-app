import 'package:json_annotation/json_annotation.dart';
import 'car_blackout.dart';
import 'user_ref.dart';

part 'car.g.dart';

@JsonSerializable()
class Car {
  const Car({
    required this.id,
    this.name = '',
    this.licensePlate = '',
    this.color,
    this.mileage,
    this.milageUnit,
    this.currency,
    this.profilePicturePath,
    this.avatar,
    this.members = const [],
    this.calendarBlackouts = const [],
  });

  final int id;
  @JsonKey(defaultValue: '')
  final String name;
  @JsonKey(defaultValue: '')
  final String licensePlate;
  final String? color;
  final int? mileage;
  final String? milageUnit;
  final String? currency;
  final String? profilePicturePath;
  final String? avatar;
  final List<UserRef> members;
  @JsonKey(includeToJson: false)
  final List<CarBlackout> calendarBlackouts;

  factory Car.fromJson(Map<String, dynamic> json) => _$CarFromJson(json);
  Map<String, dynamic> toJson() => _$CarToJson(this);

  String get iri => '/api/cars/$id';
}
