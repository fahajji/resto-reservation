import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:prbd_2526_g01/core/services/api_client.dart';
import 'package:prbd_2526_g01/models/reservation.dart';

class ReservationApi {
  static Future<List<Reservation>> fetchReservations() async {
    try {
      final response = await ApiClient.get('get_my_reservations');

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

  static Future<List<Reservation>> fetchManagementReservations(int restaurantId) async {
    try {
      final response = await ApiClient.post(
        'get_restaurant_management_reservations',
        body: jsonEncode({'p_restaurant_id': restaurantId}),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => Reservation.fromJson(e)).toList();
      } else {
        debugPrint('Erreur HTTP : ${response.statusCode} | Contenu : ${response.body}');
        throw Exception('Failed to get reservations');
      }
    } catch (e, st) {
      debugPrint('Erreur dans ReservationApi.fetchManagementReservations : $e\n$st');
      rethrow;
    }
  }

  static Future<Reservation?> fetchReservationDetails(int reservationId) async {
    try {
      final response = await ApiClient.post(
        'get_restaurant_detail',
        body: jsonEncode({'p_reservation_id': reservationId}),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);

        if (data.isEmpty) return null;

        return Reservation.fromJson(data.first);
      } else {
        debugPrint('Erreur HTTP : ${response.statusCode} | Contenu : ${response.body}');
        throw Exception('Failed to get reservation');
      }
    } catch (e, st) {
      debugPrint('Erreur dans ReservationApi.fetchReservationDetails : $e\n$st');
      rethrow;
    }
  }




}