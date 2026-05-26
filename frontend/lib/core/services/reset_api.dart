import 'package:flutter/material.dart';
import 'package:prbd_2526_g01/core/services/api_client.dart';

class ResetApi {
  static Future<void> resetDatabase() async {
    try {
      final response = await ApiClient.post(
        'reset_database',
        anonymous: true,
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception("${response.statusCode} - ${response.body}");
      }
    } catch (e, st) {
      debugPrint('$e\n$st');
      throw Exception('Failed to reset database: $e');
    }
  }
}