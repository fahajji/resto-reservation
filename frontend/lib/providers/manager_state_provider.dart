import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prbd_2526_g01/core/services/restaurant_service.dart';
import 'package:prbd_2526_g01/models/restaurant.dart';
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

    final token = authState.value!;
    return RestaurantService.fetchMyRestaurants(token);
  }
}