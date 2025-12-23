import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Менеджер для работы с JWT токенами
/// Использует FlutterSecureStorage для безопасного хранения токенов
class TokenManager {
  static const String _jwtTokenKey = 'jwt_token';
  static const String _refreshTokenKey = 'refresh_token';
  
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock,
    ),
  );

  /// Сохраняет access токен
  Future<void> saveToken(String token) async {
    await _storage.write(key: _jwtTokenKey, value: token);
  }

  /// Получает access токен
  Future<String?> getToken() async {
    return await _storage.read(key: _jwtTokenKey);
  }

  /// Сохраняет refresh токен
  Future<void> saveRefreshToken(String refreshToken) async {
    await _storage.write(key: _refreshTokenKey, value: refreshToken);
  }

  /// Получает refresh токен
  Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshTokenKey);
  }

  /// Очищает все токены (при выходе из аккаунта)
  Future<void> clearTokens() async {
    await _storage.delete(key: _jwtTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }

  /// Проверяет, есть ли сохраненный токен
  Future<bool> hasToken() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Получает токен с префиксом Bearer для Authorization header
  Future<String?> getBearerToken() async {
    final token = await getToken();
    if (token != null && token.isNotEmpty) {
      return 'Bearer $token';
    }
    return null;
  }
}
