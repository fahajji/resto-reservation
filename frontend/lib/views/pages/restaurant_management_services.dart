import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prbd_2526_g01/providers/manager_provider.dart';
import 'package:prbd_2526_g01/views/pages/edit_service.dart';
import 'package:prbd_2526_g01/views/widgets/manager_bottom_navbar.dart';
import 'package:prbd_2526_g01/views/widgets/simulated_time_banner.dart';

class RestaurantManagementServicesPage extends ConsumerStatefulWidget {
  final int restaurantId;
  final String restaurantName;

  const RestaurantManagementServicesPage({
    super.key,
    required this.restaurantId,
    required this.restaurantName,
  });

  @override
  ConsumerState<RestaurantManagementServicesPage> createState() => _RestaurantManagementServicesPageState();
}

class _RestaurantManagementServicesPageState extends ConsumerState<RestaurantManagementServicesPage> {
  late Future<List<Map<String, dynamic>>> _servicesFuture;

  final List<String> _daysOfWeekFR = [
    'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'
  ];

  @override
  void initState() {
    super.initState();
    _refreshServices();
  }

  void _refreshServices() {
    setState(() {
      _servicesFuture = ref.read(managerStateProvider.notifier).getRestaurantServices(widget.restaurantId);
    });
  }

  Future<void> _confirmDeleteService(int serviceId, String dayName, String timeRange) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        title: const Text(
          'Supprimer le service',
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 22),
        ),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer le service du $dayName ($timeRange) ?',
          style: const TextStyle(fontSize: 15, height: 1.4),
        ),
        actionsPadding: const EdgeInsets.only(right: 16, bottom: 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: const Color(0xFFFF4D4F)),
            child: const Text('Supprimer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final bool success = await ref.read(managerStateProvider.notifier).deleteService(serviceId);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Service supprimé avec succès'), backgroundColor: Colors.green),
        );
        _refreshServices();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible de supprimer ce service : des réservations sont en cours.'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      debugPrint('Erreur lors de la suppression : $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la suppression : $e'), backgroundColor: Colors.red),
      );
    }
  }

  String _formatTime(String time) => time.substring(0, 5);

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
            onPressed: _refreshServices,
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
        child: FutureBuilder<List<Map<String, dynamic>>>(
          future: _servicesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Text('Erreur : ${snapshot.error}', style: const TextStyle(color: Colors.red)),
              );
            }

            final allServices = snapshot.data ?? [];

            return Stack(
              children: [
                allServices.isEmpty
                    ? const Center(
                  child: Text(
                    'Aucun service configuré.\nCliquez sur + pour en ajouter un.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.only(top: 16.0, left: 16.0, right: 16.0, bottom: 80.0),
                  itemCount: 7,
                  itemBuilder: (context, index) {
                    final int dayId = index + 1;
                    final String dayName = _daysOfWeekFR[index];

                    final dayServices = allServices.where((s) => s['day_of_week'] == dayId).toList();

                    if (dayServices.isEmpty) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        color: Colors.grey[100],
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.grey.withOpacity(0.2)),
                        ),
                        child: ListTile(
                          leading: const Icon(Icons.schedule, color: Colors.grey),
                          title: Text(dayName, style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.bold)),
                          subtitle: const Text('Aucun service', style: TextStyle(color: Colors.grey)),
                        ),
                      );
                    }

                    final String globalSubtitle = dayServices
                        .map((s) => '${_formatTime(s['start_time'])} - ${_formatTime(s['end_time'])}')
                        .join(', ');

                    if (dayServices.length == 1) {
                      final service = dayServices.first;
                      final bool hasReservations = service['has_active_reservations'] ?? false;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: ListTile(
                          leading: const Icon(Icons.schedule, color: Colors.black54),
                          title: Text(dayName, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(globalSubtitle),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => EditServicePage(
                                        serviceId: service['service_id'],
                                        restaurantId: widget.restaurantId,
                                      ),
                                    ),
                                  ).then((_) => _refreshServices());
                                },
                              ),
                              Tooltip(
                                message: hasReservations
                                    ? 'Impossible de supprimer : des réservations non annulées utilisent ce service'
                                    : 'Supprimer le service',
                                child: IconButton(
                                  icon: Icon(
                                    Icons.delete,
                                    color: !hasReservations ? Colors.red : Colors.grey[400],
                                  ),
                                  onPressed: !hasReservations
                                      ? () => _confirmDeleteService(service['service_id'], dayName, globalSubtitle)
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: ExpansionTile(
                        leading: const Icon(Icons.schedule, color: Colors.black54),
                        title: Text(dayName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(globalSubtitle),
                        shape: const Border(),
                        children: dayServices.map((service) {
                          final String timeRange = '${_formatTime(service['start_time'])} - ${_formatTime(service['end_time'])}';
                          final bool hasReservations = service['has_active_reservations'] ?? false;

                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 32.0),
                            title: Text(timeRange, style: const TextStyle(fontSize: 15)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, size: 22),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => EditServicePage(
                                          serviceId: service['service_id'],
                                          restaurantId: widget.restaurantId,
                                        ),
                                      ),
                                    ).then((_) => _refreshServices());
                                  },
                                ),
                                Tooltip(
                                  message: hasReservations
                                      ? 'Impossible de supprimer : des réservations non annulées utilisent ce service'
                                      : 'Supprimer le service',
                                  child: IconButton(
                                    icon: Icon(
                                      Icons.delete,
                                      size: 22,
                                      color: !hasReservations ? Colors.red : Colors.grey[400],
                                    ),
                                    onPressed: !hasReservations
                                        ? () => _confirmDeleteService(service['service_id'], dayName, timeRange)
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
                Positioned(
                  bottom: 16,
                  right: 16,
                  child: FloatingActionButton(
                    heroTag: 'services_fab',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditServicePage(
                            serviceId: null,
                            restaurantId: widget.restaurantId,
                          ),
                        ),
                      ).then((_) => _refreshServices());
                    },
                    child: const Icon(Icons.add),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: ManagerBottomNavBar(
        currentIndex: 1,
        restaurantId: widget.restaurantId,
        restaurantName: widget.restaurantName,
      ),
    );
  }
}