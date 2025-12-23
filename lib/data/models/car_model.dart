import 'package:json_annotation/json_annotation.dart';

part 'car_model.g.dart';

@JsonSerializable()
class Car {
  final String? brand;
  final String? model;
  @JsonKey(name: 'license_plate')
  final String? licensePlate;
  final int? year;
  @JsonKey(name: 'engine_type')
  final String? engineType;
  final int? mileage;
  final String? vin;
  final int? id;
  @JsonKey(name: 'owner_id')
  final int? ownerId;

  Car({
    this.brand,
    this.model,
    this.licensePlate,
    this.year,
    this.engineType,
    this.mileage,
    this.vin,
    this.id,
    this.ownerId,
  });

  factory Car.fromJson(Map<String, dynamic> json) => _$CarFromJson(json);

  Map<String, dynamic> toJson() => _$CarToJson(this);
}
