import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:prbd_2526_g01/core/services/api_client.dart';

class TimeApi {

  /// Récupère la date et heure simulée actuellement configurée sur le serveur.
  static Future<DateTime?> getSimulatedTime() async {
    try {
      final response = await ApiClient.get('get_simulated_time');
      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final data = json.decode(response.body);
        return data != null ? DateTime.parse(data) : null;
      }
      return null;
    } catch (e, st) {
      debugPrint('Erreur dans TimeApi.getSimulatedTime : $e\n$st');
      return null;
    }
  }

  /// Met à jour ou réinitialise (si null) la valeur de l'horloge simulée sur le serveur backend.
  static Future<void> setSimulatedTime(DateTime? time) async {
    try {
      await ApiClient.post(
        'set_simulated_time',
        body: jsonEncode({'new_time': time?.toIso8601String()}),
      );
    } catch (e, st) {
      debugPrint('Erreur dans TimeApi.setSimulatedTime : $e\n$st');
      throw Exception('Failed to update simulated time');
    }
  }
}