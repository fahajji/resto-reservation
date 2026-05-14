class Reservation {
  final int id;
  final int client;
  final int restaurant;
  final DateTime datetime;
  final int numberOfGuest;
  final String status;
  final String? specialRequests;

  Reservation({
    required this.id,
    required this.client,
    required this.restaurant,
    required this.datetime,
    required this.numberOfGuest,
    required this.status,
    this.specialRequests,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) {
    return Reservation(
        id: json['id'] ?? 0,
        client: json['client'] ?? 0,
        restaurant: json['restaurant'] ?? 0,
        datetime: DateTime.parse(json['datetime']),
        numberOfGuest: json['number_of_guest'] ?? 0,
        status:json['status'] ?? 'unknow',
        specialRequests: json['special_request']
    );
  }

}