import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prbd_2526_g01/core/services/reservation_api.dart';
import 'package:prbd_2526_g01/core/services/restaurant_api.dart';
import 'package:prbd_2526_g01/core/services/table_api.dart';
import 'package:prbd_2526_g01/models/reservation.dart';
import 'package:prbd_2526_g01/models/restaurant.dart';
import 'package:prbd_2526_g01/models/restaurant_table.dart';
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
      throw "Impossible de confirmer l'assignation des tables.";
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
}