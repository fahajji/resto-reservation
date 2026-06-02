import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:prbd_2526_g01/core/services/api_client.dart';


class SecurityApi {

  static Future<void> signup({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    try {
      final response = await ApiClient.post(
        'signup',
        body: jsonEncode({
          'email': email,
          'password': password,
          'full_name': fullName,
          'phone': phone,
        }),
        anonymous: true,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return;
      } else {
        throw Exception('Failed to signup');
      }
    } catch (e, st) {
      debugPrint('$e\n$st');
      throw Exception('Failed to signup');
    }
  }

  static Future<bool> isFullNameAvailable(String fullName) async {
    try {
      final response = await ApiClient.post(
        'is_full_name_available',
        body: jsonEncode({'full_name': fullName}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body) as bool;
      }
      return false;
    } catch (e) {
      debugPrint('Erreur isFullNameAvailable API : $e');
      return false;
    }
  }

  static Future<bool> isEmailAvailable(String email) async {
    try {
      final response = await ApiClient.post(
        'is_email_available',
        body: jsonEncode({'email': email}),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body) as bool;
      }
      return false;
    } catch (e) {
      debugPrint('Erreur isEmailAvailable API : $e');
      return false;
    }
  }
}