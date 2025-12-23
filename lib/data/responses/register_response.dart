import 'package:json_annotation/json_annotation.dart';

part 'register_response.g.dart';

@JsonSerializable()
class RegisterResponse {
  @JsonKey(name: 'first_name')
  final String firstName;
  @JsonKey(name: 'last_name')
  final String lastName;
  @JsonKey(name: 'middle_name')
  final String middleName;
  final String phone;
  @JsonKey(name: 'birth_date')
  final String birthDate;
  final String? email; // Nullable - API возвращает null

  RegisterResponse({
    required this.firstName,
    required this.lastName,
    required this.middleName,
    required this.phone,
    required this.birthDate,
    this.email,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) =>
      _$RegisterResponseFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterResponseToJson(this);
}
