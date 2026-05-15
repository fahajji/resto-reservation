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
  });

  factory Reservation.fromJson(Map<String, dynamic> json) => Reservation(
      id: json['id'] ?? 0,
      client: json['client'] ?? 0,
      restaurant: json['restaurant'] ?? 0,
      datetime: DateTime.parse(json['datetime']),
      numberOfGuests: json['number_of_guests'] ?? 0,
      status:json['status'] ?? 'unknow',
      specialRequests: json['special_request'],
      restaurantName: json['restaurant_name'],
      restaurantCity: json['restaurant_city']
    );
}