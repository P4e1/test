import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../data/api/car_wash_api_service.dart';
import '../data/models/car_wash_booking.dart';
import '../data/requests/car_wash_booking_request.dart';

class CarWashProvider extends ChangeNotifier {
  final CarWashApiService _apiService;

  CarWashProvider(this._apiService);

  // Состояние загрузки
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Ошибки
  String? _error;
  String? get error => _error;

  // Список доступных слотов
  List<String> _availableSlots = [];
  List<String> get availableSlots => _availableSlots;

  // Список записей пользователя
  List<CarWashBooking> _myBookings = [];
  List<CarWashBooking> get myBookings => _myBookings;

  // Выбранная дата для записи
  DateTime? _selectedDate;
  DateTime? get selectedDate => _selectedDate;

  // Выбранное время для записи
  String? _selectedTime;
  String? get selectedTime => _selectedTime;

  /// Установить выбранную дату
  void setSelectedDate(DateTime? date) {
    _selectedDate = date;
    _selectedTime = null; // Сбрасываем время при смене даты
    notifyListeners();

    // Автоматически загружаем доступные слоты для новой даты
    if (date != null) {
      loadAvailableSlots(date);
    } else {
      _availableSlots = [];
    }
  }

  /// Установить выбранное время
  void setSelectedTime(String? time) {
    _selectedTime = time;
    notifyListeners();
  }

  /// Загрузить доступные временные слоты для даты
  Future<void> loadAvailableSlots(DateTime date) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final dateString =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      _availableSlots = await _apiService.getAvailableSlots(dateString);
      _error = null;
    } on DioException catch (e) {
      _error = _handleDioError(e);
      _availableSlots = [];
    } catch (e) {
      _error = 'Произошла неизвестная ошибка';
      _availableSlots = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Создать запись на автомойку
  Future<bool> createBooking(int carId) async {
    if (_selectedDate == null || _selectedTime == null) {
      _error = 'Выберите дату и время';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Создаём DateTime из выбранной даты и времени
      final timeParts = _selectedTime!.split(':');
      final bookingDateTime = DateTime(
        _selectedDate!.year,
        _selectedDate!.month,
        _selectedDate!.day,
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );

      final request = CarWashBookingRequest.fromDateTime(
        carId: carId,
        dateTime: bookingDateTime,
      );

      final booking = await _apiService.bookCarWash(request);
      
      // Добавляем новую запись в список
      _myBookings.insert(0, booking);
      
      // Сбрасываем выбранные дату и время
      _selectedDate = null;
      _selectedTime = null;
      _availableSlots = [];
      
      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error = _handleDioError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Произошла неизвестная ошибка';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Загрузить все записи пользователя
  Future<void> loadMyBookings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _myBookings = await _apiService.getMyBookings();
      // Сортируем по дате (новые сверху)
      _myBookings.sort((a, b) => b.bookingDateTime.compareTo(a.bookingDateTime));
      _error = null;
    } on DioException catch (e) {
      _error = _handleDioError(e);
      _myBookings = [];
    } catch (e) {
      _error = 'Произошла неизвестная ошибка';
      _myBookings = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Отменить запись
  Future<bool> cancelBooking(int bookingId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _apiService.cancelBooking(bookingId);
      
      // Удаляем запись из локального списка
      _myBookings.removeWhere((booking) => booking.id == bookingId);
      
      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error = _handleDioError(e);
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Произошла неизвестная ошибка';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Очистить ошибку
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Сбросить выбор
  void resetSelection() {
    _selectedDate = null;
    _selectedTime = null;
    _availableSlots = [];
    notifyListeners();
  }

  /// Обработка ошибок Dio
  String _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Превышено время ожидания. Проверьте интернет-соединение.';
      
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final data = error.response?.data;
        
        if (statusCode == 400) {
          return data?['detail'] ?? 'Некорректные данные запроса';
        } else if (statusCode == 404) {
          return 'Запись не найдена';
        } else if (statusCode == 409) {
          return 'Выбранное время уже занято';
        }
        return data?['detail'] ?? 'Ошибка сервера';
      
      case DioExceptionType.cancel:
        return 'Запрос был отменен';
      
      default:
        return 'Нет соединения с интернетом';
    }
  }

  /// Получить активные записи (не отменённые и не завершённые)
  List<CarWashBooking> get activeBookings {
    return _myBookings
        .where((b) => b.status == 'pending' || b.status == 'confirmed')
        .toList();
  }

  /// Получить прошедшие записи
  List<CarWashBooking> get pastBookings {
    return _myBookings
        .where((b) => b.status == 'completed' || b.status == 'cancelled')
        .toList();
  }
}
