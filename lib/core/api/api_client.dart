import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../constants/api_constants.dart';
import '../managers/token_manager.dart';

/// API Client на основе Dio
/// Настраивает базовые параметры, interceptors и логирование
class ApiClient {
  static Dio? _dio;
  static final TokenManager _tokenManager = TokenManager();

  static Dio get dio {
    if (_dio != null) return _dio!;

    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        headers: {
          'Accept': ApiConstants.acceptHeader,
          'Content-Type': 'application/json',
        },
      ),
    );

    // Interceptor для автоматического добавления токена
    _dio!.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Добавляем Bearer токен, если он есть
          final token = await _tokenManager.getBearerToken();
          if (token != null) {
            options.headers['Authorization'] = token;
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          // Здесь можно добавить логику refresh токена при 401 ошибке
          if (error.response?.statusCode == 401) {
            // TODO: Implement token refresh logic
            // Пример:
            // 1. Получить refresh token
            // 2. Запросить новый access token
            // 3. Сохранить новый токен
            // 4. Повторить оригинальный запрос
          }
          handler.next(error);
        },
      ),
    );

    // Логирование запросов (только в debug режиме)
    _dio!.interceptors.add(
      PrettyDioLogger(
        requestHeader: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
        error: true,
        compact: true,
        maxWidth: 90,
      ),
    );

    return _dio!;
  }

  /// Очистка instance (для тестов или полного сброса)
  static void reset() {
    _dio?.close(force: true);
    _dio = null;
  }
}
