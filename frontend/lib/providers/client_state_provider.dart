import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prbd_2526_g01/core/services/reservation_service.dart';
import 'package:prbd_2526_g01/models/reservation.dart';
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

    final token = authState.value!;
    return ReservationService.fetchReservations(token);
  }
}
