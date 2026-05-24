import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:prbd_2526_g01/core/services/api_client.dart';
import 'package:prbd_2526_g01/models/reservation.dart';

class ReservationApi {
  static Future<List<Reservation>> fetchReservations() async {
    try {
      final response = await ApiClient.get('rpc/get_my_reservations');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => Reservation.fromJson(e)).toList();
      } else {
        throw Exception('Failed to get my reservation');
      }
    } catch (e, st) {
      debugPrint('Erreur dans ReservationApi.fetchReservations : $e\n$st');
      rethrow;
    }
  }
}