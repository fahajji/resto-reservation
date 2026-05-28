import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:prbd_2526_g01/core/services/api_client.dart';
import 'package:prbd_2526_g01/models/restaurant.dart';

class RestaurantApi {
  static Future<List<Restaurant>> fetchMyRestaurants() async {
    try {
      final response = await ApiClient.get('get_my_restaurants');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Restaurant.fromJson(json)).toList();
      } else {
        throw Exception('Failed to get my restaurants');
      }
    } catch (e, st) {
      debugPrint('Erreur dans RestaurantApi.getMyRestaurants : $e\n$st');
      rethrow;
    }
  }

  static Future<List<Restaurant>> fetchSearchRestaurants(String query) async {
    try {
      final response = await ApiClient.post(
        'search_restaurants',
        body: jsonEncode({'p_search': query}),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => Restaurant.fromJson(e)).toList();
      } else {
        debugPrint("Erreur Serveur PostgREST: ${response.statusCode} -> ${response.body}");
        throw Exception('Failed to search restaurants');
      }
    } catch (e) {
      debugPrint('Erreur recherche : $e');
      rethrow;
    }
  }
}