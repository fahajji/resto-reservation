import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prbd_2526_g01/core/services/reservation_service.dart';
import 'package:prbd_2526_g01/models/reservation.dart';
import 'package:prbd_2526_g01/providers/security_provider.dart';

final reservationsProvider = FutureProvider<List<Reservation>>((ref) async {
  final authState = ref.watch(securityProvider);

  if (authState.asData?.value == null) {
    return [];
  }
  final token = authState.value!;
  return ReservationService.fetchReservations(token);
});