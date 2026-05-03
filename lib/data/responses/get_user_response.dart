import 'package:json_annotation/json_annotation.dart';
import '../models/car_model.dart';

part 'get_user_response.g.dart';

@JsonSerializable()
class GetUserResponse {
  final String phone;
  final int id;
  @JsonKey(name: 'first_name')
  final String? firstName;
  @JsonKey(name: 'last_name')
  final String? lastName;
  @JsonKey(name: 'middle_name')
  final String? middleName;
  @JsonKey(name: 'birth_date')
  final String? birthDate;
  final String? email;
  @JsonKey(name: 'insurance_policy')
  final String? insurancePolicy;
  @JsonKey(name: 'registration_certificate')
  final String? registrationCertificate;
  @JsonKey(name: 'ownership_document')
  final String? ownershipDocument;
  final List<Car>? cars;

  GetUserResponse({
    required this.phone,
    required this.id,
    this.firstName,
    this.lastName,
    this.middleName,
    this.birthDate,
    this.email,
    this.insurancePolicy,
    this.registrationCertificate,
    this.ownershipDocument,
    this.cars,
  });

  factory GetUserResponse.fromJson(Map<String, dynamic> json) =>
      _$GetUserResponseFromJson(json);

  Map<String, dynamic> toJson() => _$GetUserResponseToJson(this);

  /// Получить полное имя пользователя
  String get fullName {
    final parts = [
        lastName ?? '',
        firstName ?? '',
        middleName ?? '',
    ].where((part) => part.isNotEmpty).toList();

    return parts.isEmpty ? 'Пользователь' : parts.join(' ');
}

  /// Проверка, заполнен ли профиль
  bool get isProfileComplete {
    return firstName != null && firstName!.isNotEmpty &&
       lastName != null && lastName!.isNotEmpty &&
       birthDate != null && birthDate!.isNotEmpty;
  }
  GetUserResponse copyWith({
  String? phone,
  int? id,
  String? firstName,
  String? lastName,
  String? middleName,
  String? birthDate,
  String? email,
  String? insurancePolicy,
  String? registrationCertificate,
  String? ownershipDocument,
  List<Car>? cars,
}) {
  return GetUserResponse(
    phone: phone ?? this.phone,
    id: id ?? this.id,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    middleName: middleName ?? this.middleName,
    birthDate: birthDate ?? this.birthDate,
    email: email ?? this.email,
    insurancePolicy: insurancePolicy ?? this.insurancePolicy,
    registrationCertificate: registrationCertificate ?? this.registrationCertificate,
    ownershipDocument: ownershipDocument ?? this.ownershipDocument,
    cars: cars ?? this.cars,
  );
}
}
