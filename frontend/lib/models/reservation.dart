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
        id: json['id'],
        client: json['client'],
        restaurant: json['restaurant'],
        datetime: DateTime.parse(json['datetime']),
        numberOfGuest: json['number_of_guest'],
        status:json['status'],
        specialRequests: json['special_request']
    );
  }

}