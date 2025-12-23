import 'package:json_annotation/json_annotation.dart';

part 'create_car_response.g.dart';

@JsonSerializable()
class CreateCarResponse {
  final String brand;
  final String model;
  @JsonKey(name: 'license_plate')
  final String licensePlate;
  final String year;
  @JsonKey(name: 'engine_type')
  final String engineType;
  final String mileage;
  final String vin;
  final String id;
  @JsonKey(name: 'owner_id')
  final String ownerId;

  CreateCarResponse({
    required this.brand,
    required this.model,
    required this.licensePlate,
    required this.year,
    required this.engineType,
    required this.mileage,
    required this.vin,
    required this.id,
    required this.ownerId,
  });

  factory CreateCarResponse.fromJson(Map<String, dynamic> json) =>
      _$CreateCarResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CreateCarResponseToJson(this);
}
