import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prbd_2526_g01/core/services/simulated_time_api.dart';

final simulatedTimeProvider = AsyncNotifierProvider<SimulatedTimeNotifier, DateTime?>(() {
  return SimulatedTimeNotifier();
});

class SimulatedTimeNotifier extends AsyncNotifier<DateTime?> {
  @override
  Future<DateTime?> build() async {
    return await TimeApi.getSimulatedTime();
  }

  Future<void> changeTime(DateTime? newTime) async {
    state = const AsyncValue.loading();

    try {
      await TimeApi.setSimulatedTime(newTime);
      state = AsyncValue.data(newTime);
    } catch (err, stack) {
      state = AsyncValue.error(err, stack);
    }
  }
}

final referenceTimeProvider = Provider<DateTime>((ref) {
  final simulatedTimeAsync = ref.watch(simulatedTimeProvider);

  final DateTime? simulatedTime = simulatedTimeAsync.value;

  return simulatedTime ?? DateTime.now();
});