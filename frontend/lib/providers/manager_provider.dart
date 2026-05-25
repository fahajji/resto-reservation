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
}