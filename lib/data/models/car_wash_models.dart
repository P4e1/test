// lib/data/models/car_wash_models.dart
// Модели для автомойки

class CarWashService {
  final int id;
  final String name;
  final String description;
  final double price;
  final int durationMinutes;

  CarWashService({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.durationMinutes,
  });

  factory CarWashService.fromJson(Map<String, dynamic> json) {
    return CarWashService(
      id: json['id'],
      name: json['name'],
      description: json['description'] ?? '',
      price: (json['price'] as num).toDouble(),
      durationMinutes: json['duration_minutes'] ?? 60,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'duration_minutes': durationMinutes,
    };
  }
}

class CarWashTimeSlot {
  final String date;
  final String time;
  final bool available;

  CarWashTimeSlot({
    required this.date,
    required this.time,
    required this.available,
  });

  factory CarWashTimeSlot.fromJson(Map<String, dynamic> json) {
    return CarWashTimeSlot(
      date: json['date'],
      time: json['time'],
      available: json['available'],
    );
  }
}

class CarWashBooking {
  final int id;
  final int carId;
  final String bookingDate;
  final String bookingTime;
  final String status;
  final DateTime createdAt;
  final List<int>? serviceIds;

  CarWashBooking({
    required this.id,
    required this.carId,
    required this.bookingDate,
    required this.bookingTime,
    required this.status,
    required this.createdAt,
    this.serviceIds,
  });

  factory CarWashBooking.fromJson(Map<String, dynamic> json) {
    return CarWashBooking(
      id: json['id'],
      carId: json['car_id'],
      bookingDate: json['booking_date'],
      bookingTime: json['booking_time'],
      status: json['status'],
      createdAt: DateTime.parse(json['created_at']),
      serviceIds: json['service_ids'] != null 
          ? List<int>.from(json['service_ids']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'car_id': carId,
      'booking_date': bookingDate,
      'booking_time': bookingTime,
      if (serviceIds != null) 'service_ids': serviceIds,
    };
  }
}

class CarWashBookingRequest {
  final int carId;
  final String bookingDate;
  final String bookingTime;
  final List<int> serviceIds;

  CarWashBookingRequest({
    required this.carId,
    required this.bookingDate,
    required this.bookingTime,
    required this.serviceIds,
  });

  Map<String, dynamic> toJson() {
    return {
      'car_id': carId,
      'booking_date': bookingDate,
      'booking_time': bookingTime,
      'service_ids': serviceIds,
    };
  }
}
