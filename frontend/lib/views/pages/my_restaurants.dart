import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prbd_2526_g01/providers/manager_provider.dart';
import 'package:prbd_2526_g01/providers/security_provider.dart';
import 'package:prbd_2526_g01/providers/simulated_time_provider.dart';
import 'package:prbd_2526_g01/views/pages/restaurant_management_reservations.dart';

class MyRestaurantsPage extends ConsumerStatefulWidget {
  const MyRestaurantsPage({super.key});

  @override
  ConsumerState<MyRestaurantsPage> createState() => _MyRestaurantsPageState();
}

class _MyRestaurantsPageState extends ConsumerState<MyRestaurantsPage> {

  void _showSimulatedTimeDialog(DateTime currentSimulatedTime) {
    DateTime tempTime = currentSimulatedTime;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: const Text('Modifier le temps simulé', textAlign: TextAlign.center),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Date'),
                subtitle: Text(DateFormat('dd/MM/yyyy').format(tempTime)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final pickedDate = await showDatePicker(
                    context: context,
                    initialDate: tempTime,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2030),
                  );
                  if (pickedDate != null) {
                    setModalState(() {
                      tempTime = DateTime(
                        pickedDate.year,
                        pickedDate.month,
                        pickedDate.day,
                        tempTime.hour,
                        tempTime.minute,
                      );
                    });
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text('Heure'),
                subtitle: Text(DateFormat('HH:mm').format(tempTime)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () async {
                  final pickedTime = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(tempTime),
                  );
                  if (pickedTime != null) {
                    setModalState(() {
                      tempTime = DateTime(
                        tempTime.year,
                        tempTime.month,
                        tempTime.day,
                        pickedTime.hour,
                        pickedTime.minute,
                      );
                    });
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () async {
                await ref.read(simulatedTimeProvider.notifier).changeTime(null);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Effacer (null)'),
            ),
            ElevatedButton(
              onPressed: () async {
                await ref.read(simulatedTimeProvider.notifier).changeTime(tempTime);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Valider'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final restaurantsAsync = ref.watch(managerStateProvider);
    final theme = Theme.of(context);

    final simulatedTime = ref.watch(referenceTimeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes restaurants'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Rafraîchir les données',
            onPressed: () => ref.invalidate(managerStateProvider),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: () {
              ref.read(securityProvider.notifier).logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
        elevation: 2,
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        surfaceTintColor: Colors.transparent,
        flexibleSpace: Align(
          alignment: Alignment.topCenter,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 2.0),
              child: InkWell(
                onTap: () => _showSimulatedTimeDialog(simulatedTime),
                borderRadius: BorderRadius.circular(4),
                child: Tooltip(
                  message: 'Date/heure simulée utilisée pour les tests.\nCliquez pour modifier.',
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                    child: Text(
                      DateFormat('EEEE dd/MM/yyyy HH:mm', 'fr_FR').format(simulatedTime),
                      style: TextStyle(fontSize: 10, color: Colors.grey[400]),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: restaurantsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(child: Text('Erreur : $err')),
          data: (restaurantsList) {
            if (restaurantsList.isEmpty) {
              return const Center(child: Text('Aucun restaurant enregistré.'));
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: restaurantsList.length,
              itemBuilder: (context, index) {
                final restaurant = restaurantsList[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(Icons.restaurant, size: 40),
                    title: Text(restaurant.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(restaurant.city),
                            const SizedBox(width: 12),
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            const SizedBox(width: 2),
                            Text(
                              restaurant.rating != null ? restaurant.rating!.toStringAsFixed(1) : 'N/A',
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.access_time, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              restaurant.lastReservationDatetime != null
                                  ? 'Dernière réservation: ${DateFormat('E dd/MM/yyyy', 'fr_FR').format(restaurant.lastReservationDatetime!)}'
                                  : 'Aucune réservation',
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            ),
                          ],
                        ),
                        if (restaurant.hasPendingReservations) ...[
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.pending, size: 14, color: Colors.orange),
                              const SizedBox(width: 4),
                              Text(
                                '${restaurant.pendingResCount} Demande(s) en attente',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.orange[700],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RestaurantManagementReservationsPage(
                            restaurantId: restaurant.id,
                            restaurantName: restaurant.name,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}