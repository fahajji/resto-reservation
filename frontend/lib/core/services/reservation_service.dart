import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:prbd_2526_g01/core/services/api_client.dart';
import 'package:prbd_2526_g01/models/reservation.dart';

class ReservationService {
  static Future<List<Reservation>> fetchReservations(String token) async {
    final response = await http.post(
        Uri.parse('http://localhost:3000/rpc/get_my_reservations'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
    );

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((e) => Reservation.fromJson(e)).toList();

    } else {
      final errorBody = json.decode(response.body);
      throw Exception('Erreur ${response.statusCode} : ${errorBody['message'] ?? response.body}');
    }
  }
}