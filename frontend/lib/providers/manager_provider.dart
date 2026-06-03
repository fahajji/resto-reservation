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

  @override
  Future<List<Restaurant>> build() async {
    final authState = ref.watch(securityProvider);

    if (authState.value == null) {
      return [];
    }
    return await RestaurantApi.fetchMyRestaurants();
  }

  Future<Restaurant?> getRestaurantById(int restaurantId) async {
    try {
      final clientNotifier = ref.read(clientStateProvider.notifier);
      return await clientNotifier.getRestaurantById(restaurantId);
    } catch (e) {
      debugPrint('Erreur dans getRestaurantById : $e');
      return null;
    }
  }

  Future<List<Reservation>> getReservations(int restaurantId) async {
    try {
      return await ReservationApi.fetchManagementReservations(restaurantId);
    } catch (e) {
      throw "Something went wrong!\nPlease try again later.";
    }
  }

  Future<Reservation?> getReservation(int reservationId) async {
    try {
      return await ReservationApi.fetchReservationDetails(reservationId);
    } catch (e) {
      throw "Something went wrong!\nPlease try again later.";
    }
  }

  Future<List<RestaurantTable>> getTablesForReservation(int reservationId) async {
    try {
      return await TableApi.fetchTablesForReservation(reservationId);
    } catch (e) {
      throw "Impossible de charger les tables pour cette réservation.";
    }
  }

  Future<List<RestaurantTable>> getTablesAvailable(int reservationId) async {
    try {
      return await TableApi.fetchTablesWithAvailability(reservationId);
    } catch (e) {
      throw "Impossible de charger les tables disponibles pour cette réservation.";
    }
  }

  Future<void> confirmAndAssignTables(int reservationId, List<int> tableIds) async {
    try {
      await TableApi.confirmAndAssignTables(reservationId, tableIds);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> cancelReservation(int reservationId) async {
    try {
      await ReservationApi.cancelReservation(reservationId);
    } catch (e) {
      throw "Impossible d'annuler la réservation.";
    }
  }

  Future<void> completeReservation(int reservationId) async {
    try {
      await ReservationApi.completeReservation(reservationId);
    } catch (e) {
      throw "Impossible de marquer la réservation comme terminée.";
    }
  }

  Future<List<Map<String, dynamic>>> getRestaurantServices(int restaurantId) async {
    try {
      return await ServiceApi.getRestaurantServices(restaurantId);
    } catch (e) {
      debugPrint('Erreur Provider getRestaurantServices: $e');
      throw Exception("Impossible de trouver les services.");
    }
  }

  Future<Map<String, dynamic>> getServiceById(int serviceId) async {
    try {
      return await ServiceApi.getService(serviceId);
    } catch (e) {
      debugPrint('Erreur Provider getServiceById: $e');
      throw Exception("Impossible de charger les détails de ce service.");
    }
  }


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
    } catch (e) {
      debugPrint('Erreur Provider deleteService: $e');
      throw Exception("Échec de la suppression du service.");
    }
  }


  Future<Map<String, dynamic>> updateService({
    required int? serviceId,
    required int restaurantId, // 💡 Ajouté ici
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
    } catch (e) {
      debugPrint('Erreur Provider updateService: $e');
      throw Exception("Échec de l'enregistrement du service.");
    }
  }

  Future<List<RestaurantTable>> getTables(int restaurantId) async {
    try {
      return await TableApi.fetchRestaurantTables(restaurantId);
    } catch (e) {
      debugPrint('Erreur Provider getTables: $e');
      rethrow;
    }
  }

  Future<void> saveTable({
    int? tableId,
    required int restaurantId,
    required int newNumber,
    required int newCapacity,
  }) async {
    try {
      if (tableId != null) {
        final RestaurantTable checkedTable = await TableApi.getAndCheckTableImpact(
          tableId: tableId,
          inputNumber: newNumber,
        );

        if (checkedTable.isNumberDuplicate == true) {
          throw Exception('DUPLICATE_NUMBER');
        }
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

    } catch (e) {
      debugPrint('Erreur Provider saveTable: $e');
      rethrow;
    }
  }
}