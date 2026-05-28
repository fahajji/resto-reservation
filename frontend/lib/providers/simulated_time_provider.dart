import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prbd_2526_g01/core/services/time_api.dart';

final simulatedTimeProvider = NotifierProvider<SimulatedTimeNotifier, DateTime?>(() {
  return SimulatedTimeNotifier();
});

class SimulatedTimeNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() {
    _loadFromDatabase();
    return null;
  }

  Future<void> _loadFromDatabase() async {
    final dbTime = await TimeApi.getSimulatedTime();
    state = dbTime;
  }

  Future<void> changeTime(DateTime? newTime) async {
    await TimeApi.setSimulatedTime(newTime);
    state = newTime;
  }
}

final referenceTimeProvider = Provider<DateTime>((ref) {
  final simulatedTime = ref.watch(simulatedTimeProvider);

  return simulatedTime ?? DateTime.now();
});