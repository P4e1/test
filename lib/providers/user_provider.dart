import 'package:flutter/foundation.dart';
import '../data/responses/get_user_response.dart';
import '../core/managers/token_manager.dart';
import '../data/requests/register_request.dart';
import '../data/api/api_service.dart';
import '../core/api/api_client.dart';

class UserProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService(ApiClient.dio);
  
  GetUserResponse? _user;
  bool _isLoading = false;
  String? _error;
  DateTime? _lastFetch;
  
  // Cache validity: 5 minutes
  static const Duration _cacheValidity = Duration(minutes: 5);
  
  // Getters
  GetUserResponse? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasUser => _user != null;
  
  /// Загрузить профиль пользователя
  Future<void> loadUserProfile({bool forceRefresh = false}) async {
    // Если данные свежие и не нужен принудительный refresh
    if (!forceRefresh && _user != null && _isCacheValid()) {
      debugPrint('UserProvider: Using cached data');
      return;
    }
    
    _setLoading(true);
    _clearError();
    
    try {
      debugPrint('UserProvider: Fetching user profile from API');
      _user = await _apiService.getUserProfile();
      _lastFetch = DateTime.now();
      debugPrint('UserProvider: Profile loaded successfully');
    } catch (e) {
      _setError('Ошибка загрузки профиля: ${e.toString()}');
      debugPrint('UserProvider: Error loading profile: $e');
    } finally {
      _setLoading(false);
    }
  }
  
  /// Обновить профиль пользователя
  Future<bool> updateUserProfile(RegisterRequest request) async {
    _setLoading(true);
    _clearError();
    
    try {
      debugPrint('UserProvider: Updating user profile');
      await _apiService.registerUser(request);
      
      // Обновляем локальные данные
      _user = GetUserResponse(
        id: _user?.id ?? 0,
        phone: request.phone,
        firstName: request.firstName,
        lastName: request.lastName,
        middleName: request.middleName,
        birthDate: request.birthDate,
        email: request.email,
        insurancePolicy: request.insurancePolicy,
        registrationCertificate: request.registrationCertificate,
        ownershipDocument: request.ownershipDocument,
        cars: _user?.cars,
      );
      
      _lastFetch = DateTime.now();
      _setLoading(false);
      debugPrint('UserProvider: Profile updated successfully');
      return true;
    } catch (e) {
      _setError('Ошибка обновления профиля: ${e.toString()}');
      _setLoading(false);
      debugPrint('UserProvider: Error updating profile: $e');
      return false;
    }
  }
  
  /// Очистить данные пользователя
  void clearUser() {
    _user = null;
    _lastFetch = null;
    _clearError();
    notifyListeners();
    debugPrint('UserProvider: User data cleared');
  }

  /// Выход из аккаунта  ← ДОБАВЬ ЭТОТ МЕТОД СЮДА
  Future<void> logout() async {
    try {
      debugPrint('UserProvider: Logging out');
      
      // Очищаем токены через TokenManager
      final tokenManager = TokenManager();
      await tokenManager.clearTokens();
      
      // Очищаем данные пользователя
      _user = null;
      _lastFetch = null;
      _error = null;
      
      notifyListeners();
      debugPrint('UserProvider: Logged out successfully');
    } catch (e) {
      debugPrint('UserProvider: Error during logout: $e');
      // Даже при ошибке очищаем данные
      _user = null;
      _lastFetch = null;
      _error = null;
      notifyListeners();
    }
  }
  Future<bool> updateUserData({String? email, String? phone}) async {
    if (_user == null) {
      _setError('Пользователь не авторизован');
      return false;
    }

    _setLoading(true);
    _clearError();

    try {
      debugPrint('UserProvider: Updating user data');
      
      // Формируем данные для отправки
      final Map<String, dynamic> data = {};
      
      if (email != null) {
        data['email'] = email;
      }
      
      if (phone != null) {
        data['phone'] = phone;
      }

      // Если ничего не изменилось
      if (data.isEmpty) {
        _setLoading(false);
        return true;
      }

      final response = await _apiService.updateUser(data);
      
      // Обновляем локальные данные из RegisterResponse
      _user = _user!.copyWith(
        email: response.email ?? _user!.email,
        phone: response.phone ?? _user!.phone,
        firstName: response.firstName ?? _user!.firstName,
        lastName: response.lastName ?? _user!.lastName,
        middleName: response.middleName ?? _user!.middleName,
        birthDate: response.birthDate ?? _user!.birthDate,
      );
      
      _lastFetch = DateTime.now();
      
      _setLoading(false);
      debugPrint('UserProvider: User data updated successfully');
      return true;
    } catch (e) {
      _setError('Ошибка обновления данных: ${e.toString()}');
      _setLoading(false);
      debugPrint('UserProvider: Error updating user data: $e');
      return false;
    }
  }

  /// Проверка валидности кеша
  bool _isCacheValid() {
    if (_lastFetch == null) return false;
    final difference = DateTime.now().difference(_lastFetch!);
    return difference < _cacheValidity;
  }
  
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
  
  void _setError(String message) {
    _error = message;
    notifyListeners();
  }
  
  void _clearError() {
    _error = null;
  }
}