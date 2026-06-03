class Reservation {
  final int id;
  final int client;
  final int restaurant;
  final DateTime datetime;
  final int numberOfGuests;
  final String status;
  final String? specialRequests;
  final String restaurantName;
  final String restaurantCity;
  final String restaurantAddress;
  final String restaurantPhone;
  final String fullName;
  final String email;
  final String phoneClient;

  Reservation({
    required this.id,
    required this.client,
    required this.restaurant,
    required this.datetime,
    required this.numberOfGuests,
    required this.status,
    this.specialRequests,
    required this.restaurantName,
    required this.restaurantCity,
    required this.restaurantAddress,
    required this.restaurantPhone,
    required this.fullName,
    required this.email,
    required this.phoneClient,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    final rawRequests = json['special_requests'] as String?;
    final cleanRequests = (rawRequests == null || rawRequests.trim().isEmpty)
        ? null
        : rawRequests.trim();

    return Reservation(
      id: json['id'] ?? 0,
      client: json['client'] ?? 0,
      restaurant: json['restaurant'] ?? 0,
      datetime: DateTime.parse(json['datetime'] ?? DateTime.now().toIso8601String()),
      numberOfGuests: json['number_of_guests'] ?? 0,
      status: json['status'] ?? 'unknown',
      specialRequests: cleanRequests,
      restaurantName: json['restaurant_name'] ?? json['name'] ?? '',
      restaurantCity: json['restaurant_city'] ?? json['city'] ?? '',
      restaurantAddress: json['restaurant_address'] ?? json['address'] ?? '',
      restaurantPhone: json['restaurant_phone'] ?? json['phone'] ?? '',
      fullName: json['full_name'] ?? json['full_name_client'] ?? json['client_name'] ?? '',
      email: json['email'] ?? json['email_client'] ?? '',
      phoneClient: json['phone_client'] ?? json['client_phone'] ?? 'Non renseigné',
    );
  }
}