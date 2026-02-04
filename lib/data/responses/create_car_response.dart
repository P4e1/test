import 'package:json_annotation/json_annotation.dart';

part 'create_car_response.g.dart';

@JsonSerializable()
class CreateCarResponse {
  final int id;  
  final String? brand;
  final String? model;
  @JsonKey(name: 'license_plate')
  final String? licensePlate;
  
  CreateCarResponse({
    required this.id,
    this.brand,
    this.model,
    this.licensePlate,
  });

  factory CreateCarResponse.fromJson(Map<String, dynamic> json) =>
      _$CreateCarResponseFromJson(json);

  Map<String, dynamic> toJson() => _$CreateCarResponseToJson(this);
}