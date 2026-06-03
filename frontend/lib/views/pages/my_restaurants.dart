import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prbd_2526_g01/providers/manager_provider.dart';
import 'package:prbd_2526_g01/providers/security_provider.dart';
import 'package:prbd_2526_g01/views/pages/restaurant_management_reservations.dart';
import 'package:prbd_2526_g01/views/widgets/simulated_time_banner.dart';

class MyRestaurantsPage extends ConsumerStatefulWidget {
  const MyRestaurantsPage({super.key});

  @override
  ConsumerState<MyRestaurantsPage> createState() => _MyRestaurantsPageState();
}

class _MyRestaurantsPageState extends ConsumerState<MyRestaurantsPage> {
  String _formatPriceRange(int? priceRange) {
    if (priceRange == null || priceRange < 1) return '€';
    return '€' * priceRange;
  }

  @override
  Widget build(BuildContext context) {
    final restaurantsAsync = ref.watch(managerStateProvider);
    final theme = Theme.of(context);

    final securityNotifier = ref.watch(securityProvider.notifier);
    final String userName = securityNotifier.loggedUserName ?? 'Manager';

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
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    leading: const Icon(Icons.restaurant, size: 40, color: Colors.black54),
                    title: Padding(
                      padding: const EdgeInsets.only(bottom: 4.0),
                      child: Text(
                        restaurant.name,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(restaurant.city, style: const TextStyle(color: Colors.grey)),
                            const SizedBox(width: 12),
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            const SizedBox(width: 2),
                            Text(
                              restaurant.rating != null ? restaurant.rating!.toStringAsFixed(1) : 'N/A',
                              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _formatPriceRange(restaurant.priceRange),
                              style: const TextStyle(fontSize: 13, color: Colors.grey),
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
                                '${restaurant.pendingResCount} ${restaurant.pendingResCount > 1 ? "demandes" : "demande"} en attente',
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
                    trailing: const Icon(Icons.chevron_right, color: Colors.black54),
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