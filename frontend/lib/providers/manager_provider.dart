import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prbd_2526_g01/core/services/reservation_api.dart';
import 'package:prbd_2526_g01/core/services/restaurant_api.dart';
import 'package:prbd_2526_g01/core/services/service_api.dart';
import 'package:prbd_2526_g01/core/services/table_api.dart';
import 'package:prbd_2526_g01/models/reservation.dart';
import 'package:prbd_2526_g01/models/restaurant.dart';
import 'package:prbd_2526_g01/models/restaurant_table.dart';
import 'package:prbd_2526_g01/providers/client_provider.dart';
import 'package:prbd_2526_g01/providers/security_provider.dart';

final managerStateProvider = AsyncNotifierProvider<ManagerStateNotifier, List<Restaurant>>(() {
  return ManagerStateNotifier();
});

class ManagerStateNotifier extends AsyncNotifier<List<Restaurant>> {

  /// Initialise le provider et charge la liste des restaurants gérés par le manager connecté.
  @override
  Future<List<Restaurant>> build() async {
    final authState = ref.watch(securityProvider);

    if (authState.value == null) {
      return [];
    }
    return await RestaurantApi.fetchMyRestaurants();
  }

  /// Récupère un restaurant spécifique par son identifiant en basculant sur le clientStateProvider.
  Future<Restaurant?> getRestaurantById(int restaurantId) async {
    try {
      final clientNotifier = ref.read(clientStateProvider.notifier);
      return await clientNotifier.getRestaurantById(restaurantId);
    } catch (e, st) {
      debugPrint('Erreur dans getRestaurantById : $e\n$st');
      return null;
    }
  }

  /// Récupère toutes les réservations associées à un restaurant spécifique pour le tableau de bord manager.
  Future<List<Reservation>> getReservations(int restaurantId) async {
    try {
      return await ReservationApi.fetchManagementReservations(restaurantId);
    } catch (e, st) {
      debugPrint('Erreur Provider getReservations : $e\n$st');
      throw "Something went wrong!\nPlease try again later.";
    }
  }

  /// Obtient les détails complets d'une réservation spécifique (informations client, statut, etc.).
  Future<Reservation?> getReservation(int reservationId) async {
    try {
      return await ReservationApi.fetchReservationDetails(reservationId);
    } catch (e, st) {
      debugPrint('Erreur Provider getReservation : $e\n$st');
      throw "Something went wrong!\nPlease try again later.";
    }
  }

  /// Récupère la liste des tables qui ont été préalablement assignées à une réservation donnée.
  Future<List<RestaurantTable>> getTablesForReservation(int reservationId) async {
    try {
      return await TableApi.fetchTablesForReservation(reservationId);
    } catch (e, st) {
      debugPrint('Erreur Provider getTablesForReservation : $e\n$st');
      throw "Impossible de charger les tables pour cette réservation.";
    }
  }

  /// Liste les tables physiquement disponibles et compatibles avec les critères d'une réservation pour l'assignation.
  Future<List<RestaurantTable>> getTablesAvailable(int reservationId) async {
    try {
      return await TableApi.fetchTablesWithAvailability(reservationId);
    } catch (e, st) {
      debugPrint('Erreur Provider getTablesAvailable : $e\n$st');
      throw "Impossible de charger les tables disponibles pour cette réservation.";
    }
  }

  /// Valide et confirme une réservation en lui assignant physiquement une ou plusieurs tables du restaurant.
  Future<void> confirmAndAssignTables(int reservationId, List<int> tableIds) async {
    try {
      await TableApi.confirmAndAssignTables(reservationId, tableIds);
    } catch (e, st) {
      debugPrint('Erreur Provider confirmAndAssignTables : $e\n$st');
      rethrow;
    }
  }

  /// Annule une réservation active côté manager.
  Future<void> cancelReservation(int reservationId) async {
    try {
      await ReservationApi.cancelReservation(reservationId);
    } catch (e, st) {
      debugPrint('Erreur Provider cancelReservation : $e\n$st');
      throw "Impossible d'annuler la réservation.";
    }
  }

  /// Clôture une réservation honorée en changeant son statut vers 'completed'.
  Future<void> completeReservation(int reservationId) async {
    try {
      await ReservationApi.completeReservation(reservationId);
    } catch (e, st) {
      debugPrint('Erreur Provider completeReservation : $e\n$st');
      throw "Impossible de marquer la réservation comme terminée.";
    }
  }

  /// Récupère la liste de tous les services (créneaux horaires d'ouverture) configurés pour un restaurant.
  Future<List<Map<String, dynamic>>> getRestaurantServices(int restaurantId) async {
    try {
      return await ServiceApi.getRestaurantServices(restaurantId);
    } catch (e, st) {
      debugPrint('Erreur Provider getRestaurantServices: $e\n$st');
      throw Exception("Impossible de trouver les services.");
    }
  }

  /// Récupère les données d'un seul service à partir de son identifiant unique.
  Future<Map<String, dynamic>> getServiceById(int serviceId) async {
    try {
      return await ServiceApi.getService(serviceId);
    } catch (e, st) {
      debugPrint('Erreur Provider getServiceById: $e\n$st');
      throw Exception("Impossible de charger les détails de ce service.");
    }
  }

  /// Supprime un service existant et met à jour dynamiquement l'état local en cas de succès.
  Future<bool> deleteService(int serviceId) async {
    try {
      final bool isDeleted = await ServiceApi.deleteService(serviceId);

      if (isDeleted && state.hasValue) {
        final currentServices = state.value!;
        state = AsyncValue.data(
          currentServices.where((service) => service.id != serviceId).toList(),
        );
      }

      return isDeleted;
    } catch (e, st) {
      debugPrint('Erreur Provider deleteService: $e\n$st');
      throw Exception("Échec de la suppression du service.");
    }
  }

  /// Crée un nouveau service ou modifie un service existant en vérifiant l'impact sur les réservations.
  Future<Map<String, dynamic>> updateService({
    required int? serviceId,
    required int restaurantId,
    required int newDay,
    required String newStart,
    required String newEnd,
    required bool force,
  }) async {
    try {
      return await ServiceApi.updateServiceCheckImpact(
        serviceId: serviceId,
        restaurantId: restaurantId,
        newDay: newDay,
        newStart: newStart,
        newEnd: newEnd,
        force: force,
      );
    } catch (e, st) {
      debugPrint('Erreur Provider updateService: $e\n$st');
      throw Exception("Échec de l'enregistrement du service.");
    }
  }

  /// Charge le plan complet des tables enregistrées pour un restaurant donné.
  Future<List<RestaurantTable>> getTables(int restaurantId) async {
    try {
      return await TableApi.fetchRestaurantTables(restaurantId);
    } catch (e, st) {
      debugPrint('Erreur Provider getTables: $e\n$st');
      rethrow;
    }
  }

  /// Ajoute une table ou applique des modifications après vérification des contraintes de doublon et de capacité minimale.
  Future<void> saveTable({
    int? tableId,
    required int restaurantId,
    required int newNumber,
    required int newCapacity,
  }) async {
    try {
      final RestaurantTable checkedTable = await TableApi.getAndCheckTableImpact(
        tableId: tableId ?? 0,
        inputNumber: newNumber,
        restaurantId: restaurantId,
      );

      if (checkedTable.isNumberDuplicate == true) {
        throw Exception('DUPLICATE_NUMBER');
      }

      if (tableId != null) {
        final minAllowed = checkedTable.minRequiredCapacity ?? 1;
        if (newCapacity < minAllowed) {
          throw Exception('CAPACITY_TOO_SMALL');
        }
      }

      await TableApi.saveTable(
        tableId: tableId,
        restaurantId: restaurantId,
        number: newNumber,
        capacity: newCapacity,
      );

      ref.invalidateSelf();
      await future;

    } catch (e, st) {
      debugPrint('Erreur Provider saveTable: $e\n$st');
      rethrow;
    }
  }
}