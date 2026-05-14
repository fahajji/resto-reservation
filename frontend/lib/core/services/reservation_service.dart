import 'dart:convert';
import 'package:prbd_2526_g01/core/services/api_client.dart';
import 'package:prbd_2526_g01/models/reservation.dart';

class ReservationService {
  static Future<List<Reservation>> fetchReservations() async {
    final response  = await ApiClient.post('get_my_reservations');

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => Reservation.fromJson(e)).toList();

    } else {
      final errorBody = json.decode(response.body);
      throw Exception('Erreur ${response.statusCode} : ${errorBody['message'] ?? response.body}');
    }
  }
}