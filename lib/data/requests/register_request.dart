import 'package:json_annotation/json_annotation.dart';

part 'register_request.g.dart';

@JsonSerializable()
class RegisterRequest {
  final String phone;
  @JsonKey(name: 'first_name')
  final String firstName;
  @JsonKey(name: 'last_name')
  final String lastName;
  @JsonKey(name: 'middle_name')
  final String middleName;
  @JsonKey(name: 'birth_date')
  final String birthDate;
  final String email;
  @JsonKey(name: 'insurance_policy')
  final String insurancePolicy;
  @JsonKey(name: 'registration_certificate')
  final String registrationCertificate;
  @JsonKey(name: 'ownership_document')
  final String ownershipDocument;

  RegisterRequest({
    required this.phone,
    required this.firstName,
    required this.lastName,
    required this.middleName,
    required this.birthDate,
    required this.email,
    required this.insurancePolicy,
    required this.registrationCertificate,
    required this.ownershipDocument,
  });

  factory RegisterRequest.fromJson(Map<String, dynamic> json) =>
      _$RegisterRequestFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterRequestToJson(this);
}
