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
}