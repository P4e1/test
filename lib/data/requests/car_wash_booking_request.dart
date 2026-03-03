import 'package:json_annotation/json_annotation.dart';

part 'car_wash_booking_request.g.dart';

@JsonSerializable()
class CarWashBookingRequest {
  @JsonKey(name: 'car_id')
  final int carId;
  @JsonKey(name: 'booking_date')
  final String bookingDate; // format: "2024-02-10"
  @JsonKey(name: 'booking_time')
  final String bookingTime; // format: "14:00:00"

  CarWashBookingRequest({
    required this.carId,
    required this.bookingDate,
    required this.bookingTime,
  });

  factory CarWashBookingRequest.fromJson(Map<String, dynamic> json) =>
      _$CarWashBookingRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CarWashBookingRequestToJson(this);

  // Вспомогательный конструктор из DateTime
  factory CarWashBookingRequest.fromDateTime({
    required int carId,
    required DateTime dateTime,
  }) {
    final date =
        '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
    final time =
        '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}:00';

    return CarWashBookingRequest(
      carId: carId,
      bookingDate: date,
      bookingTime: time,
    );
  }
}
