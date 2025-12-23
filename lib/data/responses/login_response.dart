import 'package:json_annotation/json_annotation.dart';

part 'login_response.g.dart';

@JsonSerializable()
class LoginResponse {
  final String message;
  final String code; // API возвращает String "1145"
  @JsonKey(name: 'expires_in')
  final int expiresIn; // API возвращает int 300

  LoginResponse({
    required this.message,
    required this.code,
    required this.expiresIn,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) =>
      _$LoginResponseFromJson(json);

  Map<String, dynamic> toJson() => _$LoginResponseToJson(this);
}
