import 'package:dio/dio.dart';
import '../responses/login_response.dart';
import '../responses/register_response.dart';
import '../responses/verify_code_response.dart';
import '../responses/create_car_response.dart';
import '../responses/get_user_response.dart';
import '../requests/register_request.dart';
import '../requests/create_car_request.dart';
import '../models/car_model.dart';

/// API Service без Retrofit - ручная реализация на чистом Dio
class ApiService {
  final Dio _dio;

  ApiService(this._dio);

  // ==================== AUTH ====================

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

  // ==================== USERS ====================

  /// Регистрация пользователя (обновление профиля)
  Future<RegisterResponse> registerUser(RegisterRequest request) async {
    final response = await _dio.patch(
      'api/v1/users/me',
      data: request.toJson(),
    );
    
    return RegisterResponse.fromJson(response.data);
  }

  Future<RegisterResponse> updateUser(Map<String, dynamic> data) async {
    final response = await _dio.patch(
      'api/v1/users/me',
      data: data,
    );
    return RegisterResponse.fromJson(response.data); 
  }

  /// Получение профиля текущего пользователя
  Future<GetUserResponse> getUserProfile() async {
    final response = await _dio.get('api/v1/users/me');
    return GetUserResponse.fromJson(response.data['data']); // важно!
  }

  // ==================== CARS ====================

  /// Создание автомобиля (минимальные поля)
  Future<CreateCarResponse> createCar(CreateCarRequest request) async {
    final response = await _dio.post(
      'api/v1/cars/',
      data: request.toJson(),
    );
    return CreateCarResponse.fromJson(response.data);
  }

  /// Получить список всех автомобилей пользователя
  Future<List<Car>> getCars({
    int skip = 0,
    int limit = 100,
    String? search,
  }) async {
    final response = await _dio.get(
      'api/v1/cars/',
      queryParameters: {
        'skip': skip,
        'limit': limit,
        if (search != null && search.isNotEmpty) 'search': search,
      },
    );

    // Если возвращается {"success":true,"data":[...]}
    final List<dynamic> data = response.data;
    return data.map((json) => Car.fromJson(json)).toList();
  }

  /// Получить один автомобиль по ID
  Future<Car> getCar(int carId) async {
    final response = await _dio.get('api/v1/cars/$carId');
    return Car.fromJson(response.data);
  }

  /// Обновление автомобиля (все поля)
  Future<Car> updateCar(int carId, CreateCarRequest request) async {
    final response = await _dio.patch(
      'api/v1/cars/$carId',
      data: request.toJson(),
    );
    return Car.fromJson(response.data); 
  }

  /// Удаление автомобиля
  Future<void> deleteCar(int carId) async {
    await _dio.delete('api/v1/cars/$carId');
  }
}