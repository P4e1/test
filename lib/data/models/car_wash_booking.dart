import 'package:json_annotation/json_annotation.dart';

part 'car_wash_booking.g.dart';

@JsonSerializable()
class CarWashBooking {
  final int id;
  @JsonKey(name: 'car_id')
  final int carId;
  @JsonKey(name: 'booking_date')
  final String bookingDate; // format: "2024-02-10"
  @JsonKey(name: 'booking_time')
  final String bookingTime; // format: "14:00:00"
  @JsonKey(name: 'created_at')
  final String createdAt;
  final String status; // "pending", "confirmed", "completed", "cancelled"

  CarWashBooking({
    required this.id,
    required this.carId,
    required this.bookingDate,
    required this.bookingTime,
    required this.createdAt,
    required this.status,
  });

  factory CarWashBooking.fromJson(Map<String, dynamic> json) =>
      _$CarWashBookingFromJson(json);

  Map<String, dynamic> toJson() => _$CarWashBookingToJson(this);

  // Вспомогательные методы
  DateTime get bookingDateTime {
    final date = DateTime.parse(bookingDate);
    final timeParts = bookingTime.split(':');
    return DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(timeParts[0]),
      int.parse(timeParts[1]),
    );
  }

  String get formattedDate {
    final date = DateTime.parse(bookingDate);
    return '${date.day}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  String get formattedTime {
    final timeParts = bookingTime.split(':');
    return '${timeParts[0]}:${timeParts[1]}';
  }

  String get statusText {
    switch (status) {
      case 'pending':
        return 'Ожидает подтверждения';
      case 'confirmed':
        return 'Подтверждена';
      case 'completed':
        return 'Завершена';
      case 'cancelled':
        return 'Отменена';
      default:
        return status;
    }
  }

  bool get canBeCancelled {
    return status == 'pending' || status == 'confirmed';
  }
}
