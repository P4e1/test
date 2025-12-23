import 'package:json_annotation/json_annotation.dart';

part 'create_car_request.g.dart';

@JsonSerializable()
class CreateCarRequest {
  final String brand;
  final String model;
  @JsonKey(name: 'license_plate')
  final String licensePlate;

  CreateCarRequest({
    required this.brand,
    required this.model,
    required this.licensePlate,
  });

  factory CreateCarRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateCarRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateCarRequestToJson(this);
}
