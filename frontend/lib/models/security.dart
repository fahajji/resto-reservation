import 'dart:convert';
import 'package:prbd_2526_g01/core/services/api_client.dart';

class Security {
  static Future<String?> login(String email, String password) async {
    final response = await ApiClient.post(
      'login',
      body: json.encode({'email': email, 'password': password}),
      anonymous: true,
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to login');
    }
    final dynamic body = json.decode(response.body);
    String token = body['token'];
    return token;
  }

  static Future<bool> checkFullNameAvailable(String fullName) async {
    final response = await ApiClient.post(
      'is_full_name_available',
      body: json.encode({'full_name': fullName}),
      anonymous: true,
    );
    if (response.statusCode != 200) {
      final dynamic body = json.decode(response.body);
      throw Exception('Failed to validate full name\n\n${body['message']}');
    }
    return json.decode(response.body) as bool;
  }

  static Future<bool> checkEmailAvailable(String email) async {
    final response = await ApiClient.post(
      'is_email_available',
      body: json.encode({'email': email}),
      anonymous: true,
    );
    if (response.statusCode != 200) {
      final dynamic body = json.decode(response.body);
      throw Exception('Failed to validate email\n\n${body['message']}');
    }
    return json.decode(response.body) as bool;
  }
}