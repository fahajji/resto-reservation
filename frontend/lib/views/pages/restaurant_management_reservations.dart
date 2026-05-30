import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prbd_2526_g01/models/reservation.dart';
import 'package:prbd_2526_g01/providers/manager_provider.dart';
import 'package:prbd_2526_g01/views/pages/reservation_details_manager.dart';
import 'package:prbd_2526_g01/views/widgets/simulated_time_banner.dart';
import 'package:prbd_2526_g01/views/pages/edit_service.dart';
import 'package:prbd_2526_g01/views/pages/edit_table.dart';

class RestaurantManagementReservationsPage extends ConsumerStatefulWidget {
  final int restaurantId;
  final String restaurantName;

  const RestaurantManagementReservationsPage({
    super.key,
    required this.restaurantId,
    required this.restaurantName,
  });

  @override
  ConsumerState<RestaurantManagementReservationsPage> createState() =>
      _RestaurantManagementReservationsPage();
}

class _RestaurantManagementReservationsPage
    extends ConsumerState<RestaurantManagementReservationsPage> {
  String _selectedFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(widget.restaurantName),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Rafraîchir les données',
            onPressed: () {
              // 💡 Invalide le cache pour forcer une nouvelle requête réseau vers PostgreSQL
              ref.invalidate(managerStateProvider);
              setState(() {});
            },
          ),
        ],
        elevation: 2,
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        surfaceTintColor: Colors.transparent,
        flexibleSpace: const Align(
          alignment: Alignment.topCenter,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(top: 2.0),
              child: SimulatedTimeBanner(),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 0),
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: 'all',
                    icon: Icon(Icons.list, size: 24),
                    tooltip: 'Toutes',
                  ),
                  ButtonSegment(
                    value: 'pending',
                    icon: Icon(Icons.pending, size: 24, color: Colors.orange),
                    tooltip: 'En attente',
                  ),
                  ButtonSegment(
                    value: 'confirmed',
                    icon: Icon(Icons.check_circle, size: 24, color: Colors.green),
                    tooltip: 'Confirmées',
                  ),
                  ButtonSegment(
                    value: 'completed',
                    icon: Icon(Icons.event_available, size: 24, color: Colors.blue),
                    tooltip: 'Terminées',
                  ),
                  ButtonSegment(
                    value: 'cancelled',
                    icon: Icon(Icons.cancel, size: 24, color: Colors.red),
                    tooltip: 'Annulées',
                  ),
                ],
                selected: {_selectedFilter},
                onSelectionChanged: (newSelection) {
                  setState(() {
                    _selectedFilter = newSelection.first;
                  });
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: FutureBuilder<List<Reservation>>(
                future: ref
                    .read(managerStateProvider.notifier)
                    .getReservations(widget.restaurantId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          'Erreur : ${snapshot.error}',
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    );
                  }

                  final reservations = snapshot.data ?? [];

                  if (reservations.isEmpty) {
                    return const Center(
                      child: Text('Aucune réservation pour ce restaurant.'),
                    );
                  }

                  final filteredReservations = _selectedFilter == 'all'
                      ? reservations
                      : reservations.where((r) => r.status == _selectedFilter).toList();

                  if (filteredReservations.isEmpty) {
                    return const Center(
                      child: Text('Aucune réservation ne correspond à ce filtre.'),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: filteredReservations.length,
                    itemBuilder: (context, index) {
                      final res = filteredReservations[index];

                      IconData statusIcon = Icons.help;
                      Color iconColor = Colors.grey;
                      if (res.status == 'pending') { statusIcon = Icons.pending; iconColor = Colors.orange; }
                      else if (res.status == 'confirmed') { statusIcon = Icons.check_circle; iconColor = Colors.green; }
                      else if (res.status == 'completed') { statusIcon = Icons.event_available; iconColor = Colors.blue; }
                      else if (res.status == 'cancelled') { statusIcon = Icons.cancel; iconColor = Colors.red; }

                      final dateStr = DateFormat('E dd/MM/yyyy', 'fr_FR').format(res.datetime);
                      final heureStr = DateFormat('HH:mm', 'fr_FR').format(res.datetime);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ReservationDetailsManagerPage(
                                  reservationId: res.id,
                                ),
                              ),
                            ).then((_) {
                              setState(() {});
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 32,
                                  height: 32,
                                  child: Icon(statusIcon, size: 32, color: iconColor),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        res.fullName,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.access_time, size: 16),
                                          const SizedBox(width: 4),
                                          Text(
                                            '$dateStr à $heureStr',
                                            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                                          ),
                                          const SizedBox(width: 12),
                                          const Icon(Icons.people, size: 16),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${res.numberOfGuests} convives',
                                            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,
        onTap: (index) async {
          if (index == 0) {
            return;
          }

          if (index == 1) {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EditServicePage(
                  // 💡 Adaptation aux paramètres définis par ton équipier
                  reservationId: widget.restaurantId,
                  restaurantName: widget.restaurantId,
                ),
              ),
            );
            setState(() {});
          }

          if (index == 2) {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EditTablePage(
                  // 💡 Adaptation aux paramètres définis par ton équipier
                  reservationId: widget.restaurantId,
                  restaurantName: widget.restaurantId,
                ),
              ),
            );
            setState(() {});
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.book),
            label: 'Réservations',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.schedule),
            label: 'Services',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.table_restaurant),
            label: 'Tables',
          ),
        ],
      ),
    );
  }
}