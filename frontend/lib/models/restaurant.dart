class Restaurant {
  final int id;
  final String name;
  final String address;
  final String city;
  final String phone;
  final String? description;
  final double? rating;
  final int priceRange;
  final int slotDuration;
  final List<RestaurantService> services;
  final DateTime? lastReservationDatetime;
  final String? lastReservationStatus;
  final bool hasPendingReservations;
  final int pendingResCount;



  Restaurant({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.phone,
    this.description,
    this.rating,
    required this.priceRange,
    required this.slotDuration,
    required this.services,
    this.lastReservationDatetime,
    this.lastReservationStatus,
    required this.hasPendingReservations,
    required this.pendingResCount,

  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    var servicesList = <RestaurantService>[];
    if (json['services_json'] != null) {
      final List<dynamic> servicesJson = json['services_json'];
      servicesList = servicesJson.map((e) => RestaurantService.fromJson(e)).toList();
    }


    return Restaurant(
      id: json['id'] as int,
      name: json['name'] as String,
      address: json['address'] as String,
      city: json['city'] as String,
      phone: json['phone'] as String,
      description: json['description'] as String?,
      rating: (json.containsKey('rating') && json['rating'] != null)
          ? (json['rating'] as num).toDouble()
          : null,
      priceRange: json['price_range'] as int? ?? 1,
      slotDuration: json['slot_duration'] as int? ?? 30,
      services: servicesList,
      lastReservationDatetime: json['last_reservation_date'] != null
          ? DateTime.parse(json['last_reservation_date'] as String)
          : null,
      lastReservationStatus: json['last_reservation_status'] as String?,
      hasPendingReservations: json['has_pending_res'] as bool? ?? false,
      pendingResCount: json['pending_res_count'] as int? ?? 0,
    );
  }
}

class RestaurantService {
  final int dayOfWeek;
  final String startTime;
  final String endTime;

  RestaurantService({
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
  });

  factory RestaurantService.fromJson(Map<String, dynamic> json) {
    return RestaurantService(
      dayOfWeek: json['day_of_week'] as int,
      startTime: json['start_time'] as String,
      endTime: json['end_time'] as String,
    );
  }
}