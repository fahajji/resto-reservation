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
        final Map<String, dynamic> error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Failed to confirm and assign tables');
      }
    } catch (e, st) {
      debugPrint('$e\n$st');
      rethrow;
    }
  }

  static Future<List<RestaurantTable>> fetchRestaurantTables(int restaurantId) async {
    try {
      final response = await ApiClient.post(
        'get_restaurant_tables',
        body: jsonEncode({'p_restaurant_id': restaurantId}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => RestaurantTable.fromJson(e)).toList();
      } else {
        debugPrint('Erreur HTTP TableApi.fetchRestaurantTables : ${response.statusCode}');
        throw Exception('Failed to load restaurant tables');
      }
    } catch (e, st) {
      debugPrint('Erreur dans TableApi.fetchRestaurantTables : $e\n$st');
      rethrow;
    }
  }

  static Future<RestaurantTable> getAndCheckTableImpact({
    required int tableId,
    required int inputNumber,
  }) async {
    try {
      final response = await ApiClient.post(
        'get_and_check_table_impact',
        body: jsonEncode({
          'p_table_id': tableId,
          'p_input_number': inputNumber,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final List<dynamic> data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          return RestaurantTable.fromJson(data.first);
        }
        throw Exception('Table introuvable.');
      } else {
        throw Exception('Erreur serveur lors de la vérification de la table.');
      }
    } catch (e, st) {
      debugPrint('Erreur TableApi getAndCheckTableImpact: $e\n$st');
      rethrow;
    }
  }

  static Future<void> saveTable({
    int? tableId,
    required int restaurantId,
    required int number,
    required int capacity,
  }) async {
    final response = await ApiClient.post(
      'save_table_data',
      body: jsonEncode({
        'p_table_id': tableId,
        'p_restaurant_id': restaurantId,
        'p_table_number': number,
        'p_capacity': capacity,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erreur lors de l\'enregistrement de la table.');
    }
  }
}