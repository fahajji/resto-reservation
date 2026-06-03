import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prbd_2526_g01/core/services/simulated_time_api.dart';

/// Provider global qui expose l'état asynchrone de la date et heure simulée du système.
final simulatedTimeProvider = AsyncNotifierProvider<SimulatedTimeNotifier, DateTime?>(() {
  return SimulatedTimeNotifier();
});

class SimulatedTimeNotifier extends AsyncNotifier<DateTime?> {

  /// Récupère la date et heure simulée actuelle depuis le serveur lors de l'initialisation.
  @override
  Future<DateTime?> build() async {
    try {
      return await TimeApi.getSimulatedTime();
    } catch (e, st) {
      debugPrint('Erreur lors du build de la date simulée: $e\n$st');
      rethrow;
    }
  }

  /// Modifie la date et l'heure simulée sur le backend et met à jour l'état local du provider.
  Future<void> changeTime(DateTime? newTime) async {
    state = const AsyncValue.loading();

    try {
      await TimeApi.setSimulatedTime(newTime);
      state = AsyncValue.data(newTime);
    } catch (err, stack) {
      debugPrint('Erreur lors du changement de date simulée: $err\n$stack');
      state = AsyncValue.error(err, stack);
    }
  }
}

/// Provider synchrone utilitaire qui expose une DateTime "réelle" de référence :
/// retourne la date simulée si elle existe, sinon bascule sur la date système locale.
final referenceTimeProvider = Provider<DateTime>((ref) {
  final simulatedTimeAsync = ref.watch(simulatedTimeProvider);
  final DateTime? simulatedTime = simulatedTimeAsync.value;

  return simulatedTime ?? DateTime.now();
});