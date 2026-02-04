import 'package:json_annotation/json_annotation.dart';

part 'create_car_request.g.dart';

@JsonSerializable()
class CreateCarRequest {
  final String brand;
  final String model;
  @JsonKey(name: 'license_plate')
  final String licensePlate;
  
  // Опциональные поля для PATCH запроса
  @JsonKey(includeIfNull: false)
  final int? year;
  @JsonKey(name: 'engine_type', includeIfNull: false)
  final String? engine;
  @JsonKey(includeIfNull: false)
  final int? mileage;
  @JsonKey(includeIfNull: false)
  final String? vin;
  @JsonKey(name: 'insurance_policy', includeIfNull: false)
  final String? insurancePolicy;
  @JsonKey(name: 'registration_certificate', includeIfNull: false)
  final String? registrationCertificate;
  @JsonKey(name: 'ownership_document', includeIfNull: false)
  final String? ownershipDocument;
  
  CreateCarRequest({
    required this.brand,
    required this.model,
    required this.licensePlate,
    this.year,
    this.engine,
    this.mileage,
    this.vin,
    this.insurancePolicy,
    this.registrationCertificate,
    this.ownershipDocument,
  });

  factory CreateCarRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateCarRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CreateCarRequestToJson(this);
}
