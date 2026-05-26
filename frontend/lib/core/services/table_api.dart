import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:prbd_2526_g01/core/services/api_client.dart';
import 'package:prbd_2526_g01/models/restaurant_table.dart';

class TableApi {

  static Future<List<RestaurantTable>> fetchTablesForReservation(int reservationId) async {
    try {
      final response = await ApiClient.post(
        'get_reservation_tables',
        body: jsonEncode({'p_reservation_id': reservationId}),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => RestaurantTable.fromJson(e)).toList();
      } else {
        debugPrint('Erreur HTTP TableApi : ${response.statusCode} | ${response.body}');
        throw Exception('Failed to load tables for reservation');
      }
    } catch (e, st) {
      debugPrint('Erreur dans TableApi.fetchTablesForReservation : $e\n$st');
      rethrow;
    }
  }

  static Future<List<RestaurantTable>> fetchTablesWithAvailability(int reservationId) async {
    try {
      final response = await ApiClient.post(
        'get_tables_with_availability',
        body: jsonEncode({'p_reservation_id': reservationId}),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => RestaurantTable.fromJson(e)).toList();
      } else {
        debugPrint('Erreur HTTP TableApi : ${response.statusCode} | ${response.body}');
        throw Exception('Failed to load tables for reservation');
      }
    } catch (e, st) {
      debugPrint('Erreur dans TableApi.fetchTablesWithAvailability : $e\n$st');
      rethrow;
    }
  }

  static Future<void> confirmAndAssignTables(int reservationId, List<int> tableIds) async {
    try {
      final response = await ApiClient.post(
        'confirm_and_assign_tables',
        body: jsonEncode({
          'p_reservation_id': reservationId,
          'p_table_ids': tableIds,
        }),
      );
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to confirm and assign tables');
      }
    } catch (e, st) {
      debugPrint('$e\n$st');
      throw Exception('Failed to confirm and assign tables');
    }
  }
}