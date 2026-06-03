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

  /// Initialise le provider et charge la liste initiale des réservations du client connecté.
  @override
  Future<List<Reservation>> build() async {
    final authState = ref.watch(securityProvider);

    if (authState.value == null) {
      return [];
    }

    return await ReservationApi.fetchReservations();
  }

  /// Récupère les détails complets d'une réservation spécifique via son identifiant.
  Future<Reservation?> getReservation(int reservationId) async {
    try {
      return await ReservationApi.fetchReservationDetails(reservationId);
    } catch (e, st) {
      debugPrint('Erreur getReservation: $e\n$st');
      throw "Something went wrong!\nPlease try again later.";
    }
  }

  /// Effectue une recherche textuelle pour filtrer et obtenir la liste des restaurants correspondants.
  Future<List<Restaurant>> getSearchRestaurants(String query) async {
    try {
      return await RestaurantApi.fetchSearchRestaurants(query);
    } catch (e, st) {
      debugPrint('Erreur getSearchRestaurants: $e\n$st');
      throw "Something went wrong!\nPlease try again later.";
    }
  }

  /// Recherche et retourne un restaurant spécifique par son identifiant unique.
  Future<Restaurant?> getRestaurantById(int restaurantId) async {
    try {
      final fetchedRestaurants = await RestaurantApi.fetchSearchRestaurants('');
      return fetchedRestaurants.firstWhere((res) => res.id == restaurantId);
    } catch (e, st) {
      debugPrint('Erreur dans getRestaurantById : $e\n$st');
      return null;
    }
  }

  /// Soumet et enregistre une nouvelle demande de réservation pour un restaurant donné.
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
    } catch (e, st) {
      debugPrint('Erreur Provider saveReservation : $e\n$st');
      rethrow;
    }
  }

  /// Charge les créneaux horaires encore disponibles pour une date et un nombre de convives définis.
  Future<List<Map<String, dynamic>>> loadAvailableSlots({
    required int restaurantId,
    required DateTime date,
    required int numGuests,
    int? reservationId,
  }) async {
    try {
      final String formattedDate = DateFormat('yyyy-MM-dd').format(date);
      final response = await ReservationApi.fetchAvailableSlots(
        restaurantId: restaurantId,
        date: formattedDate,
        numGuests: numGuests,
        reservationId: reservationId,
      );
      return response;
    } catch (e, st) {
      debugPrint('Erreur Provider loadAvailableSlots : $e\n$st');
      rethrow;
    }
  }

  /// Modifie les critères d'une réservation existante et actualise l'état local en cas de succès.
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
    } catch (e, st) {
      debugPrint('Erreur Provider updateReservation : $e\n$st');
      rethrow;
    }
  }

  /// Transmet une demande d'annulation de réservation de la part du client et force la mise à jour de la liste.
  Future<bool> cancelReservationClient(int reservationId) async {
    try {
      await ReservationApi.cancelReservationClient(reservationId);
      ref.invalidateSelf();
      return true;
    } catch (e, st) {
      debugPrint('Erreur Provider cancelReservationClient : $e\n$st');
      return false;
    }
  }

  /// Force le rechargement complet de l'état du provider pour actualiser l'affichage des réservations.
  Future<void> refreshReservations() async {
    state = const AsyncLoading();
    ref.invalidateSelf();
    await future;
  }
}