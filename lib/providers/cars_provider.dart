import 'package:flutter/foundation.dart';
import '../data/models/car_model.dart';
import '../data/requests/create_car_request.dart';
import '../data/api/api_service.dart';
import '../core/api/api_client.dart';

class CarsProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService(ApiClient.dio);
  
  List<Car> _cars = [];
  bool _isLoading = false;
  String? _error;
  DateTime? _lastFetch;
  
  static const Duration _cacheValidity = Duration(minutes: 5);
  
  // Getters
  List<Car> get cars => _cars;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasCars => _cars.isNotEmpty;
  int get carsCount => _cars.length;
  
  /// Загрузить автомобили пользователя
  Future<void> loadCars({
    bool forceRefresh = false,
    String? search,
  }) async {
    if (!forceRefresh && _cars.isNotEmpty && _isCacheValid()) {
      debugPrint('CarsProvider: Using cached data');
      return;
    }
    
    _setLoading(true);
    _clearError();
    
    try {
      debugPrint('CarsProvider: Fetching cars from API');
      _cars = await _apiService.getCars(search: search);  // ✅ ИСПОЛЬЗУЕМ getCars()
      _lastFetch = DateTime.now();
      debugPrint('CarsProvider: Loaded ${_cars.length} cars');
    } catch (e) {
      _setError('Ошибка загрузки автомобилей: ${e.toString()}');
      debugPrint('CarsProvider: Error loading cars: $e');
    } finally {
      _setLoading(false);
    }
  }
  
  /// Получить один автомобиль по ID
  Future<Car?> loadCar(int carId) async {
    _setLoading(true);
    _clearError();
    
    try {
      debugPrint('CarsProvider: Fetching car $carId');
      final car = await _apiService.getCar(carId);
      
      // Обновляем в кеше если есть
      final index = _cars.indexWhere((c) => c.id == carId);
      if (index != -1) {
        _cars[index] = car;
      }
      
      _setLoading(false);
      return car;
    } catch (e) {
      _setError('Ошибка загрузки автомобиля: ${e.toString()}');
      _setLoading(false);
      debugPrint('CarsProvider: Error loading car: $e');
      return null;
    }
  }
  
  /// Создать новый автомобиль
  Future<bool> createCar(CreateCarRequest request) async {
    _setLoading(true);
    _clearError();
    
    try {
      debugPrint('CarsProvider: Creating new car');
      final response = await _apiService.createCar(request);
      
      // Добавляем новый автомобиль в список
      final newCar = Car(
        id: response.id,
        brand: request.brand,
        model: request.model,
        licensePlate: request.licensePlate,
        vin: request.vin,
        year: request.year,
        engine: request.engine,
        mileage: request.mileage,
        insurancePolicy: request.insurancePolicy,
        registrationCertificate: request.registrationCertificate,
        ownershipDocument: request.ownershipDocument,
      );
      _cars.add(newCar);
      
      _lastFetch = DateTime.now();
      _setLoading(false);
      debugPrint('CarsProvider: Car created successfully');
      return true;
    } catch (e) {
      _setError('Ошибка создания автомобиля: ${e.toString()}');
      _setLoading(false);
      debugPrint('CarsProvider: Error creating car: $e');
      return false;
    }
  }
  
  /// Обновить автомобиль
  Future<bool> updateCar(int carId, CreateCarRequest request) async {
    _setLoading(true);
    _clearError();
    
    try {
      debugPrint('CarsProvider: Updating car $carId');
      final updatedCar = await _apiService.updateCar(carId, request);
      
      // Обновляем автомобиль в списке
      final index = _cars.indexWhere((car) => car.id == carId);
      if (index != -1) {
        _cars[index] = updatedCar;
        _lastFetch = DateTime.now();
      }
      
      _setLoading(false);
      debugPrint('CarsProvider: Car updated successfully');
      return true;
    } catch (e) {
      _setError('Ошибка обновления автомобиля: ${e.toString()}');
      _setLoading(false);
      debugPrint('CarsProvider: Error updating car: $e');
      return false;
    }
  }
  
  /// Удалить автомобиль
  Future<bool> deleteCar(int carId) async {
    _setLoading(true);
    _clearError();
    
    try {
      debugPrint('CarsProvider: Deleting car $carId');
      await _apiService.deleteCar(carId);
      
      // Удаляем из списка
      _cars.removeWhere((car) => car.id == carId);
      _lastFetch = DateTime.now();
      
      _setLoading(false);
      debugPrint('CarsProvider: Car deleted successfully');
      return true;
    } catch (e) {
      _setError('Ошибка удаления автомобиля: ${e.toString()}');
      _setLoading(false);
      debugPrint('CarsProvider: Error deleting car: $e');
      return false;
    }
  }
  
  /// Получить автомобиль по ID из кеша
  Car? getCarById(int id) {
    try {
      return _cars.firstWhere((car) => car.id == id);
    } catch (e) {
      return null;
    }
  }
  
  /// Поиск автомобилей
  Future<void> searchCars(String query) async {
    await loadCars(forceRefresh: true, search: query);
  }
  
  /// Очистить данные
  void clearCars() {
    _cars = [];
    _lastFetch = null;
    _clearError();
    notifyListeners();
    debugPrint('CarsProvider: Cars data cleared');
  }
  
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
