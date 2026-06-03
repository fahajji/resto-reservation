import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prbd_2526_g01/providers/client_provider.dart';
import 'package:prbd_2526_g01/providers/security_provider.dart';
import 'package:prbd_2526_g01/views/pages/reservation_details.dart';
import 'package:prbd_2526_g01/views/pages/search_restaurants.dart';
import 'package:prbd_2526_g01/views/widgets/simulated_time_banner.dart';

class HomeClientPage extends ConsumerStatefulWidget {
  const HomeClientPage({super.key});

  @override
  ConsumerState<HomeClientPage> createState() => _HomeClientPageState();
}

class _HomeClientPageState extends ConsumerState<HomeClientPage> {
  String _selectedFilter = 'pending';

  String _getEmptyMessageLabel() {
    switch (_selectedFilter) {
      case 'pending':
        return 'en attente';
      case 'confirmed':
        return 'confirmée';
      case 'completed':
        return 'terminée';
      case 'cancelled':
        return 'annulée';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final reservationsAsync = ref.watch(clientStateProvider);
    final theme = Theme.of(context);

    final securityNotifier = ref.watch(securityProvider.notifier);
    final String userName = securityNotifier.loggedUserName ?? 'Client';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes réservations'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SearchRestaurantsPage(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Rafraîchir',
            onPressed: () async {
              await ref.read(clientStateProvider.notifier).refreshReservations();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion ($userName)',
            onPressed: () {
              ref.read(securityProvider.notifier).logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
        elevation: 2,
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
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
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: theme.colorScheme.primaryContainer,
                  selectedForegroundColor: theme.colorScheme.onPrimaryContainer,
                ),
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
                onSelectionChanged: (Set<String> newSelection) {
                  setState(() {
                    _selectedFilter = newSelection.first;
                  });
                },
              ),
            ),
            Expanded(
              child: reservationsAsync.when(
                data: (reservations) {
                  final filteredList = _selectedFilter == 'all'
                      ? reservations
                      : reservations.where((r) => r.status == _selectedFilter).toList();

                  if (filteredList.isEmpty) {
                    final filterLabel = _getEmptyMessageLabel();
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 80,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 24),
                          Text(
                            _selectedFilter == 'all'
                                ? "Aucune réservation"
                                : "Aucune réservation $filterLabel",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Créez votre première réservation !",
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    itemCount: filteredList.length,
                    itemBuilder: (context, index) {
                      final res = filteredList[index];

                      IconData statusIcon;
                      Color statusColor;
                      switch (res.status) {
                        case 'confirmed':
                          statusIcon = Icons.check_circle;
                          statusColor = Colors.green;
                          break;
                        case 'pending':
                          statusIcon = Icons.pending;
                          statusColor = Colors.orange;
                          break;
                        case 'cancelled':
                          statusIcon = Icons.cancel;
                          statusColor = Colors.red;
                          break;
                        case 'completed':
                          statusIcon = Icons.event_available;
                          statusColor = Colors.blue;
                          break;
                        default:
                          statusIcon = Icons.help_outline;
                          statusColor = Colors.grey;
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ReservationDetailsPage(reservationId: res.id),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Row(
                              children: [
                                Tooltip(
                                  message: res.status,
                                  child: Icon(statusIcon, size: 32, color: statusColor),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        res.restaurantName,
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          const Icon(Icons.place, size: 16, color: Colors.grey),
                                          const SizedBox(width: 4),
                                          Text(
                                            res.restaurantCity,
                                            style: const TextStyle(fontSize: 13, color: Colors.grey),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          const Icon(Icons.access_time, size: 14, color: Colors.grey),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${DateFormat('E dd/MM/yyyy', 'fr_FR').format(res.datetime)} à ${DateFormat('HH:mm', 'fr_FR').format(res.datetime)}',
                                            style: const TextStyle(fontSize: 13),
                                          ),
                                          const SizedBox(width: 12),
                                          const Icon(Icons.people, size: 14, color: Colors.grey),
                                          const SizedBox(width: 4),
                                          Text('${res.numberOfGuests} convives'),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.chevron_right, color: Colors.grey),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(child: Text('Erreur: $err')),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const SearchRestaurantsPage(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle réservation'),
      ),
    );
  }
}