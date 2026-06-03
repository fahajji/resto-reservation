import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:prbd_2526_g01/core/services/api_client.dart';

class ServiceApi {
  static Future<List<Map<String, dynamic>>> getRestaurantServices(int restaurantId) async {
    try {
      final response = await ApiClient.post(
        'get_restaurant_services',
        body: jsonEncode({
          'p_restaurant_id': restaurantId,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final List<dynamic> data = jsonDecode(response.body);
        return List<Map<String, dynamic>>.from(data);
      } else {
        throw Exception('Impossible de charger les services du restaurant.');
      }
    } catch (e, st) {
      debugPrint('Erreur getRestaurantServices: $e\n$st');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> getService(int serviceId) async {
    try {
      final response = await ApiClient.post(
        'get_service',
        body: jsonEncode({
          'p_service_id': serviceId,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);

        if (data is List && data.isNotEmpty) {
          return Map<String, dynamic>.from(data.first);
        }
        if (data is Map) {
          return Map<String, dynamic>.from(data);
        }

        throw Exception('Format de données invalide.');
      } else {
        throw Exception('Impossible de charger le service du restaurant.');
      }
    } catch (e, st) {
      debugPrint('Erreur getService: $e\n$st');
      rethrow;
    }
  }

  static Future<bool> deleteService(int serviceId) async {
    try {
      final response = await ApiClient.post(
        'delete_service',
        body: jsonEncode({
          'p_service_id': serviceId,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body) as bool;
      } else {
        throw Exception('Erreur serveur lors de la suppression.');
      }
    } catch (e, st) {
      debugPrint('Erreur ServiceApi deleteService: $e\n$st');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> updateServiceCheckImpact({
    required int? serviceId,
    required int restaurantId,
    required int newDay,
    required String newStart,
    required String newEnd,
    required bool force,
  }) async {
    try {
      final response = await ApiClient.post(
        'update_service_check_impact',
        body: jsonEncode({
          'p_service_id': (serviceId == 0 || serviceId == null) ? null : serviceId,
          'p_restaurant_id': restaurantId,
          'p_new_day': newDay,
          'p_new_start': newStart,
          'p_new_end': newEnd,
          'p_force': force,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data is List && data.isNotEmpty) {
          return Map<String, dynamic>.from(data.first);
        }
        return Map<String, dynamic>.from(data);
      } else {
        debugPrint('🚨 Erreur HTTP backend : ${response.statusCode} - ${response.body}');
        throw Exception('Impossible d\'enregistrer le service.');
      }
    } catch (e, st) {
      debugPrint('Erreur updateServiceCheckImpact: $e\n$st');
      rethrow;
    }
  }
}