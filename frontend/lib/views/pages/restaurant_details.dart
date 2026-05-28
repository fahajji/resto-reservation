import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prbd_2526_g01/models/restaurant.dart';
import 'package:prbd_2526_g01/providers/client_provider.dart';
import 'package:prbd_2526_g01/providers/simulated_time_provider.dart';
import 'package:prbd_2526_g01/views/pages/reservation_form.dart';

class RestaurantDetailsPage extends ConsumerStatefulWidget {
  final int restaurantId;

  const RestaurantDetailsPage({
    super.key,
    required this.restaurantId,
  });

  @override
  ConsumerState<RestaurantDetailsPage> createState() => _RestaurantDetailsPageState();
}

class _RestaurantDetailsPageState extends ConsumerState<RestaurantDetailsPage> {
  late Future<Restaurant?> _restaurantFuture;

  @override
  void initState() {
    super.initState();
    _loadRestaurant();
  }

  void _loadRestaurant() {
    _restaurantFuture = ref.read(clientStateProvider.notifier).getRestaurantById(widget.restaurantId);
  }

  String _getHoursForDay(List<RestaurantService> services, int dayNum) {
    final dayServices = services.where((s) => s.dayOfWeek == dayNum).toList();
    if (dayServices.isEmpty) return 'Fermé';

    return dayServices.map((s) => '${s.startTime} - ${s.endTime}').join(',\n');
  }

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
              child: const Text('Effacer (Reset)'),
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
    final theme = Theme.of(context);

    final simulatedTime = ref.watch(referenceTimeProvider);

    return FutureBuilder<Restaurant?>(
      future: _restaurantFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text('Erreur : ${snapshot.error}', style: const TextStyle(color: Colors.red)),
            ),
          );
        }

        final restaurant = snapshot.data;

        if (restaurant == null) {
          return const Scaffold(
            body: Center(child: Text('Restaurant introuvable.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const Text('Détails du restaurant'),
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Rafraîchir les données',
                onPressed: () {
                  ref.invalidate(clientStateProvider);
                  setState(() {
                    _loadRestaurant();
                  });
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
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.grey[400],
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    restaurant.name,
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 22),
                      const SizedBox(width: 4),
                      Text(
                        restaurant.rating?.toStringAsFixed(1) ?? 'N/A',
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        '€' * restaurant.priceRange,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Colors.black54),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.location_on, size: 18, color: Colors.black87),
                      const SizedBox(width: 4),
                      Text(
                        restaurant.city,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      const Icon(Icons.place, size: 18, color: Colors.grey),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          restaurant.address,
                          style: TextStyle(color: Colors.grey[600], fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    'Description',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    restaurant.description ?? 'Aucune description disponible.',
                    style: TextStyle(color: Colors.grey[800], fontSize: 14, height: 1.4),
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    'Horaires',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            _buildRowHoraire('Lundi', _getHoursForDay(restaurant.services, 1)),
                            _buildRowHoraire('Mardi', _getHoursForDay(restaurant.services, 2)),
                            _buildRowHoraire('Mercredi', _getHoursForDay(restaurant.services, 3)),
                            _buildRowHoraire('Jeudi', _getHoursForDay(restaurant.services, 4)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          children: [
                            _buildRowHoraire('Vendredi', _getHoursForDay(restaurant.services, 5)),
                            _buildRowHoraire('Samedi', _getHoursForDay(restaurant.services, 6)),
                            _buildRowHoraire('Dimanche', _getHoursForDay(restaurant.services, 7)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ReservationFormPage(
                              restaurant: restaurant,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add, size: 20),
                      label: const Text('Réserver', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: theme.colorScheme.primary.withOpacity(0.04),
                        side: BorderSide(color: theme.colorScheme.primary.withOpacity(0.2)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRowHoraire(String jour, String heures) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 75,
            child: Text(
              jour,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.black87),
            ),
          ),
          Expanded(
            child: Text(
              heures,
              style: TextStyle(fontSize: 13, color: Colors.grey[800], height: 1.2),
            ),
          ),
        ],
      ),
    );
  }
}