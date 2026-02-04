import 'package:json_annotation/json_annotation.dart';

part 'car_model.g.dart';

@JsonSerializable()
class Car {
  final int id;
  final String brand;
  final String model;
  @JsonKey(name: 'license_plate')
  final String licensePlate;
  final int? year;
  @JsonKey(name: 'engine_type')
  final String? engine;
  final int? mileage;
  final String? vin;
  @JsonKey(name: 'insurance_policy')
  final String? insurancePolicy;
  @JsonKey(name: 'registration_certificate')
  final String? registrationCertificate;
  @JsonKey(name: 'ownership_document')
  final String? ownershipDocument;
  @JsonKey(name: 'owner_id')
  final int? ownerId;
  
  Car({
    required this.id,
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
    this.ownerId,
  });

  factory Car.fromJson(Map<String, dynamic> json) {
    // Обработка опечатки в API response (registration_certificat без 'e')
    if (json.containsKey('registration_certificat') && 
        !json.containsKey('registration_certificate')) {
      json['registration_certificate'] = json['registration_certificat'];
    }
    return _$CarFromJson(json);
  }

  Map<String, dynamic> toJson() => _$CarToJson(this);
  
  Car copyWith({
    int? id,
    String? brand,
    String? model,
    String? licensePlate,
    int? year,
    String? engine,
    int? mileage,
    String? vin,
    String? insurancePolicy,
    String? registrationCertificate,
    String? ownershipDocument,
    int? ownerId,
  }) {
    return Car(
      id: id ?? this.id,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      licensePlate: licensePlate ?? this.licensePlate,
      year: year ?? this.year,
      engine: engine ?? this.engine,
      mileage: mileage ?? this.mileage,
      vin: vin ?? this.vin,
      insurancePolicy: insurancePolicy ?? this.insurancePolicy,
      registrationCertificate: registrationCertificate ?? this.registrationCertificate,
      ownershipDocument: ownershipDocument ?? this.ownershipDocument,
      ownerId: ownerId ?? this.ownerId,
    );
  }
}
