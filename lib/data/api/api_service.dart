import 'package:dio/dio.dart';
import '../responses/login_response.dart';
import '../responses/register_response.dart';
import '../responses/verify_code_response.dart';
import '../responses/create_car_response.dart';
import '../responses/get_user_response.dart';
import '../requests/register_request.dart';
import '../requests/create_car_request.dart';

/// API Service без Retrofit - ручная реализация на чистом Dio
/// Это надёжнее и проще в отладке
class ApiService {
  final Dio _dio;

  ApiService(this._dio);

  /// Отправка кода подтверждения на номер телефона
  Future<LoginResponse> sendCode(String phone) async {
    final response = await _dio.post(
      'auth/send-code',
      queryParameters: {'phone': phone},
    );
    return LoginResponse.fromJson(response.data);
  }

  /// Верификация кода подтверждения
  Future<VerifyCodeResponse> verifyCode(String phone, String code) async {
    final response = await _dio.post(
      'auth/verify-code',
      queryParameters: {
        'phone': phone,
        'code': code,
      },
    );
    return VerifyCodeResponse.fromJson(response.data);
  }

  /// Регистрация пользователя (обновление профиля)
  Future<RegisterResponse> registerUser(
    String token,
    RegisterRequest request,
  ) async {
    final response = await _dio.patch(
      'api/v1/users/me',
      data: request.toJson(),
      options: Options(
        headers: {'Authorization': token},
      ),
    );
    return RegisterResponse.fromJson(response.data);
  }

  /// Создание автомобиля
  Future<CreateCarResponse> createCar(
    String token,
    CreateCarRequest request,
  ) async {
    final response = await _dio.post(
      'api/v1/cars/',
      data: request.toJson(),
      options: Options(
        headers: {'Authorization': token},
      ),
    );
    return CreateCarResponse.fromJson(response.data);
  }

  /// Получение профиля текущего пользователя
  Future<GetUserResponse> getUserProfile(String token) async {
    final response = await _dio.get(
      'api/v1/users/me',
      options: Options(
        headers: {'Authorization': token},
      ),
    );
    return GetUserResponse.fromJson(response.data);
  }
}

