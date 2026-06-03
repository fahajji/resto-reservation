import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prbd_2526_g01/core/services/reservation_api.dart';
import 'package:prbd_2526_g01/core/services/restaurant_api.dart';
import 'package:prbd_2526_g01/models/reservation.dart';
import 'package:prbd_2526_g01/models/restaurant.dart';
import 'package:prbd_2526_g01/providers/security_provider.dart';

final clientStateProvider = AsyncNotifierProvider<ClientStateNotifier, List<Reservation>>(() {
  return ClientStateNotifier();
});

class ClientStateNotifier extends AsyncNotifier<List<Reservation>> {

  @override
  Future<List<Reservation>> build() async {
    final authState = ref.watch(securityProvider);

    if (authState.value == null) {
      return [];
    }

    return await ReservationApi.fetchReservations();
  }

  Future<Reservation?> getReservation(int reservationId) async {
    try {
      return await ReservationApi.fetchReservationDetails(reservationId);
    } catch (e) {
      throw "Something went wrong!\nPlease try again later.";
    }
  }
  Future<List<Restaurant>> getSearchRestaurants(String query) async {
    try {
      return await RestaurantApi.fetchSearchRestaurants(query);
    } catch (e) {
      throw "Something went wrong!\nPlease try again later.";
    }
  }

  Future<Restaurant?> getRestaurantById(int restaurantId) async {
    try {
      final fetchedRestaurants = await RestaurantApi.fetchSearchRestaurants('');

      return fetchedRestaurants.firstWhere((res) => res.id == restaurantId);
    } catch (e) {
      debugPrint('Erreur dans getRestaurantById : $e');
      return null;
    }
  }

  Future<bool> saveReservation({
    required int restaurantId,
    required DateTime dateTime,
    required int numGuests,
    required String specialRequests,
  }) async {
    try {
      final success = await ReservationApi.saveReservation(
        restaurantId: restaurantId,
        dateTime: dateTime,
        numGuests: numGuests,
        specialRequests: specialRequests.isEmpty ? null : specialRequests,
      );
      return success;
    } catch (e) {
      debugPrint('Erreur Provider saveReservation : $e');
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> loadAvailableSlots({
    required int restaurantId,
    required DateTime date,
    required int numGuests,
    int? reservationId,
  }) async {
    final String formattedDate = DateFormat('yyyy-MM-dd').format(date);

    final response = await ReservationApi.fetchAvailableSlots(
      restaurantId: restaurantId,
      date: formattedDate,
      numGuests: numGuests,
      reservationId: reservationId,
    );

    return response;
  }

  Future<bool> editReservation({
    required int reservationId,
    required DateTime dateTime,
    required int numGuests,
    required String specialRequests,
  }) async {
    try {
      final success = await ReservationApi.editReservation(
        reservationId: reservationId,
        dateTime: dateTime,
        numGuests: numGuests,
        specialRequests: specialRequests.isEmpty ? null : specialRequests,
      );

      if (success) {
        ref.invalidateSelf();
      }
      return success;
    } catch (e) {
      debugPrint('Erreur Provider updateReservation : $e');
      rethrow;
    }
  }

  Future<bool> cancelReservationClient(int reservationId) async {
    try {
      await ReservationApi.cancelReservationClient(reservationId);

      ref.invalidateSelf();
      return true;
    } catch (e) {
      debugPrint('Erreur Provider cancelReservation : $e');
      return false;
    }
  }

  Future<void> refreshReservations() async {
    state = const AsyncLoading();
    ref.invalidateSelf();
    await future;
  }
}
