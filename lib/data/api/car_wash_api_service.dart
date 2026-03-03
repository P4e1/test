import 'package:dio/dio.dart';
import '../models/car_wash_booking.dart';
import '../requests/car_wash_booking_request.dart';

class CarWashApiService {
  final Dio _dio;

  CarWashApiService(this._dio);

  /// Получить доступные временные слоты для записи
  /// GET /api/v1/services/car_wash/available-slots?date=2024-02-10
  Future<List<String>> getAvailableSlots(String date) async {
    try {
      final response = await _dio.get(
        '/api/v1/services/car_wash/available-slots',
        queryParameters: {'date': date},
      );

      // API возвращает список доступных времён: ["09:00:00", "10:00:00", ...]
      if (response.data is List) {
        return List<String>.from(response.data);
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  /// Создать запись на автомойку
  /// POST /api/v1/services/car_wash/book
  Future<CarWashBooking> bookCarWash(CarWashBookingRequest request) async {
    try {
      final response = await _dio.post(
        '/api/v1/services/car_wash/book',
        data: request.toJson(),
      );

      return CarWashBooking.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  /// Получить все записи текущего пользователя
  /// GET /api/v1/services/car_wash/my-bookings
  Future<List<CarWashBooking>> getMyBookings() async {
    try {
      final response = await _dio.get(
        '/api/v1/services/car_wash/my-bookings',
      );

      if (response.data is List) {
        return (response.data as List)
            .map((item) => CarWashBooking.fromJson(item))
            .toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  /// Получить информацию о конкретной записи
  /// GET /api/v1/services/car_wash/booking/{booking_id}
  Future<CarWashBooking> getBooking(int bookingId) async {
    try {
      final response = await _dio.get(
        '/api/v1/services/car_wash/booking/$bookingId',
      );

      return CarWashBooking.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  /// Отменить запись
  /// DELETE /api/v1/services/car_wash/cancel/{booking_id}
  Future<void> cancelBooking(int bookingId) async {
    try {
      await _dio.delete(
        '/api/v1/services/car_wash/cancel/$bookingId',
      );
    } catch (e) {
      rethrow;
    }
  }
}
