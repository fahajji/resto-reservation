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

  static Future<void> cancelReservation(int reservationId) async {
    try {
      final response = await ApiClient.post(
        'cancel_reservation_by_manager',
        body: jsonEncode({
          'p_reservation_id': reservationId,
        }),
      );
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to confirm cancel reservation');
      }
    } catch (e, st) {
      debugPrint('$e\n$st');
      throw Exception('Failed to confirm cancel reservation');
    }
  }

  static Future<void> completeReservation(int reservationId) async {
    try {
      final response = await ApiClient.post(
        'complete_reservation',
        body: jsonEncode({
          'p_reservation_id': reservationId,
        }),
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to complete reservation');
      }
    } catch (e, st) {
      debugPrint('$e\n$st');
      throw Exception('Failed to complete reservation');
    }
  }

  static Future<bool> saveReservation({
    required int restaurantId,
    required DateTime dateTime,
    required int numGuests,
    required String? specialRequests,
  }) async {
    try {
      final response = await ApiClient.post(
        'save_reservation',
        body: jsonEncode({
          'p_restaurant_id': restaurantId,
          'p_datetime': dateTime.toIso8601String(),
          'p_num_guests': numGuests,
          'p_special_requests': specialRequests,
        }),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Erreur HTTP saveReservation : $e');
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> fetchAvailableSlots({
    required int restaurantId,
    required String date,
    required int numGuests,
  }) async {
    try {
      final response = await ApiClient.post(
        'get_available_slots',
        body: jsonEncode({
          'p_restaurant_id': restaurantId,
          'p_date': date,
          'p_num_guests': numGuests,
        }),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data);
      } else {
        print("STATUS CODE: ${response.statusCode}");
        print("RESPONSE BODY: ${response.body}");
        throw Exception('Erreur lors de la récupération des créneaux');

      }
    } catch (e) {
      debugPrint('Erreur fetchAvailableSlots : $e');
      rethrow;
    }
  }
}