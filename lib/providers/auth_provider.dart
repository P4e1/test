import 'package:flutter/material.dart';  
import 'package:provider/provider.dart'; 
import '../core/managers/token_manager.dart';
import '../core/managers/phone_manager.dart';
import '../data/api/api_service.dart';
import '../core/api/api_client.dart';
import '../data/responses/verify_code_response.dart';
import '../data/responses/get_user_response.dart';
import 'user_provider.dart';  
import 'cars_provider.dart';  

/// Provider для управления состоянием авторизации
class AuthProvider extends ChangeNotifier {
  final TokenManager _tokenManager = TokenManager();
  final PhoneManager _phoneManager = PhoneManager();
  late final ApiService _apiService;

  bool _isLoading = false;
  String? _error;
  String? _currentPhone;
  bool _isCodeMode = false;

  AuthProvider() {
    _apiService = ApiService(ApiClient.dio);
  }

  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get currentPhone => _currentPhone;
  bool get isCodeMode => _isCodeMode;

  /// Отправка кода на телефон
  Future<bool> sendCode(String phone) async {
    _setLoading(true);
    _clearError();

    try {
      final fullPhone = '7$phone'; // Добавляем код страны
      await _apiService.sendCode(fullPhone);
      
      _currentPhone = phone;
      _isCodeMode = true;
      _setLoading(false);
      
      debugPrint('Code sent successfully to: $fullPhone');
      return true;
    } catch (e) {
      _setError('Ошибка отправки кода: ${e.toString()}');
      _setLoading(false);
      debugPrint('Error sending code: $e');
      return false;
    }
  }

  /// Проверка кода и авторизация
  Future<VerifyCodeResponse?> verifyCode(String code) async {
    if (_currentPhone == null) {
      _setError('Номер телефона не найден');
      return null;
    }

    _setLoading(true);
    _clearError();

    try {
      final fullPhone = '7$_currentPhone';
      final response = await _apiService.verifyCode(fullPhone, code);
      
      // Сохраняем токен
      if (response.accessToken != null) {
        await _tokenManager.saveToken(response.accessToken!);
        await _phoneManager.savePhone(fullPhone);
        debugPrint('Token saved successfully');
      }
      
      _setLoading(false);
      return response;
    } catch (e) {
      _setError('Неверный код подтверждения');
      _setLoading(false);
      debugPrint('Error verifying code: $e');
      return null;
    }
  }

  /// Получение профиля пользователя
  Future<GetUserResponse?> getUserProfile() async {
  try {
    final response = await _apiService.getUserProfile();
    return response;
  } catch (e) {
    _setError('Ошибка загрузки профиля');
    return null;
  }
}

  /// Проверка, авторизован ли пользователь
  Future<bool> isAuthenticated() async {
    return await _tokenManager.hasToken();
  }

  /// Выход из аккаунта
  Future<void> logout(BuildContext context) async {
  await _tokenManager.clearTokens();
  await _phoneManager.clearPhone();
  
  // Очистить данные в других провайдерах
  if (context.mounted) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final carsProvider = Provider.of<CarsProvider>(context, listen: false);
    
    userProvider.clearUser();
    carsProvider.clearCars();
  }
  
  _currentPhone = null;
  _isCodeMode = false;
  _clearError();
  notifyListeners();
  
  debugPrint('AuthProvider: User logged out');
}

  /// Сброс к начальному состоянию (ввод телефона)
  void resetToPhoneMode() {
    _isCodeMode = false;
    _clearError();
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    Future.microtask(() => notifyListeners());
  }

  void _setError(String message) {
    _error = message;
    Future.microtask(() => notifyListeners());
  }

  void _clearError() {
    _error = null;
  }
}
