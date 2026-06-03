import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:prbd_2526_g01/core/services/api_client.dart';


class SecurityApi {

  /// Enregistre un nouvel utilisateur (client) de manière anonyme dans le système.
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
      debugPrint('Erreur dans SecurityApi.signup : $e\n$st');
      throw Exception('Failed to signup');
    }
  }

  /// Vérifie auprès de la base de données si un nom complet est libre pour l'inscription.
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
    } catch (e, st) {
      debugPrint('Erreur dans SecurityApi.isFullNameAvailable : $e\n$st');
      return false;
    }
  }

  /// Vérifie auprès du serveur si une adresse email est disponible et n'est pas déjà utilisée par un autre compte.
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
    } catch (e, st) {
      debugPrint('Erreur dans SecurityApi.isEmailAvailable : $e\n$st');
      return false;
    }
  }
}