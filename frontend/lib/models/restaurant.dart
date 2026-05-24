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
    this.lastReservationDatetime,
    this.lastReservationStatus,
    required this.hasPendingReservations,
    required this.pendingResCount,
  });

  factory Restaurant.fromJson(Map<String, dynamic> json) {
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
      priceRange: json['price_range'] as int,
      slotDuration: json['slot_duration'] as int,
      lastReservationDatetime: json['last_reservation_date'] != null
          ? DateTime.parse(json['last_reservation_date'] as String)
          : null,
      lastReservationStatus: json['status'] as String?,
      hasPendingReservations: json['has_pending_res'] as bool? ?? false,
      pendingResCount: json['pending_res_count'] as int? ?? 0,
    );
  }
}