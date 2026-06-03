import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prbd_2526_g01/models/reservation.dart';
import 'package:prbd_2526_g01/models/restaurant_table.dart';
import 'package:prbd_2526_g01/providers/manager_provider.dart';
import 'package:prbd_2526_g01/providers/simulated_time_provider.dart';
import 'package:prbd_2526_g01/views/pages/assign_tables.dart';
import 'package:prbd_2526_g01/views/widgets/simulated_time_banner.dart';

class ReservationDetailsManagerPage extends ConsumerStatefulWidget {
  final int reservationId;

  const ReservationDetailsManagerPage({
    super.key,
    required this.reservationId,
  });

  @override
  ConsumerState<ReservationDetailsManagerPage> createState() => _ReservationDetailsPageState();
}

class _ReservationDetailsPageState extends ConsumerState<ReservationDetailsManagerPage> {
  late Future<List<dynamic>> _dataFuture;

  @override
  void initState() {
    super.initState();
    _initDataFetch();
  }

  void _initDataFetch() {
    _dataFuture = Future.wait([
      ref.read(managerStateProvider.notifier).getReservation(widget.reservationId),
      ref.read(managerStateProvider.notifier).getTablesForReservation(widget.reservationId),
    ]);
  }

  void _refreshData() {
    setState(() {
      _initDataFetch();
    });
  }

  Future<bool> _showConfirmDialog(BuildContext context, String actionMessage) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: const Text('Confirmation'),
        content: Text('Êtes-vous sûr de vouloir $actionMessage cette réservation ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Non'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFFF4D4F),
            ),
            child: const Text(
              'Oui',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    ) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final globalSimulatedTime = ref.watch(referenceTimeProvider);

    return FutureBuilder<List<dynamic>>(
      future: _dataFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (snapshot.hasError) {
          debugPrint('Erreur lors du chargement des détails de la réservation: ${snapshot.error}\n${snapshot.stackTrace}');
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Erreur de chargement : ${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),
          );
        }

        final reservation = snapshot.data![0] as Reservation?;
        final assignedTables = snapshot.data![1] as List<RestaurantTable>;

        if (reservation == null) {
          return const Scaffold(body: Center(child: Text('Réservation introuvable.')));
        }

        assignedTables.sort((a, b) => a.tableNumber.compareTo(b.tableNumber));

        final dateStr = DateFormat('E dd/MM/yyyy', 'fr_FR').format(reservation.datetime);
        final heureStr = DateFormat('HH:mm', 'fr_FR').format(reservation.datetime);

        final bool canComplete = !globalSimulatedTime.isBefore(reservation.datetime);
        final bool isPending = reservation.status == 'pending';
        final bool isConfirmed = reservation.status == 'confirmed';

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const Text('Détails de la réservation'),
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Rafraîchir les données',
                onPressed: _refreshData,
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Informations client',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(Icons.person, size: 20, color: Colors.grey),
                              const SizedBox(width: 8),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    const TextSpan(text: 'Nom: ', style: TextStyle(fontWeight: FontWeight.bold)),
                                    TextSpan(text: reservation.fullName),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.email, size: 20, color: Colors.grey),
                              const SizedBox(width: 8),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    const TextSpan(text: 'Email: ', style: TextStyle(fontWeight: FontWeight.bold)),
                                    TextSpan(text: reservation.email.isNotEmpty ? reservation.email : 'Non renseigné'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.phone, size: 20, color: Colors.grey),
                              const SizedBox(width: 8),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    const TextSpan(text: 'Téléphone: ', style: TextStyle(fontWeight: FontWeight.bold)),
                                    TextSpan(text: (reservation.phoneClient != null && reservation.phoneClient!.isNotEmpty) ? reservation.phoneClient : 'Non renseigné'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Détails de la réservation',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(Icons.restaurant),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  reservation.restaurantName,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Divider(),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 20),
                              const SizedBox(width: 8),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    const TextSpan(text: 'Date: ', style: TextStyle(fontWeight: FontWeight.bold)),
                                    TextSpan(text: dateStr),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.access_time, size: 20),
                              const SizedBox(width: 8),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    const TextSpan(text: 'Heure: ', style: TextStyle(fontWeight: FontWeight.bold)),
                                    TextSpan(text: heureStr),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.people, size: 20),
                              const SizedBox(width: 8),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    const TextSpan(text: 'Nombre de convives: ', style: TextStyle(fontWeight: FontWeight.bold)),
                                    TextSpan(text: '${reservation.numberOfGuests}'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.info, size: 20),
                              const SizedBox(width: 8),
                              const Text('Statut: ', style: TextStyle(fontWeight: FontWeight.bold)),
                              _buildStatusChip(reservation.status),
                            ],
                          ),

                          if (reservation.specialRequests != null && reservation.specialRequests!.trim().isNotEmpty) ...[
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 8),
                            const Text(
                              'Demandes spéciales',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              reservation.specialRequests!,
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.0, vertical: 8.0),
                    child: Text(
                      'Tables assignées',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),

                  if (isPending && assignedTables.isEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: Text(
                        'Aucune table assignée (en attente de confirmation)',
                        style: TextStyle(color: Colors.grey[600], fontStyle: FontStyle.italic),
                      ),
                    ),
                  ] else if (assignedTables.isEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: Text(
                        'Aucune table assignée.',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                  ] else ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                        child: Column(
                          children: assignedTables.asMap().entries.map((entry) {
                            final index = entry.key;
                            final table = entry.value;

                            return Padding(
                              padding: EdgeInsets.only(
                                top: index == 0 ? 0.0 : 6.0,
                                bottom: index == assignedTables.length - 1 ? 0.0 : 6.0,
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.table_restaurant, size: 20, color: Colors.black87),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Table ${table.tableNumber}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(width: 16),

                                  Text(
                                    '(${table.capacity} place${table.capacity > 1 ? 's' : ''})',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),

                  if (isPending || isConfirmed) ...[
                    Column(
                      children: [
                        if (isPending)
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AssignTablesPage(
                                      reservationId: widget.reservationId,
                                    ),
                                  ),
                                ).then((_) {
                                  _refreshData();
                                });
                              },
                              icon: const Icon(Icons.table_restaurant),
                              label: const Text('Confirmer et assigner tables'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.colorScheme.primaryContainer,
                                foregroundColor: theme.colorScheme.onPrimaryContainer,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ),

                        if (isConfirmed) ...[
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: !canComplete
                                  ? null
                                  : () async {
                                final isConfirmedAction = await _showConfirmDialog(context, 'marquer comme terminée');
                                if (isConfirmedAction && context.mounted) {
                                  try {
                                    await ref.read(managerStateProvider.notifier).completeReservation(widget.reservationId);

                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('La réservation a été marquée comme terminée.'),
                                          backgroundColor: Colors.green,
                                        ),
                                      );
                                      _refreshData();
                                    }
                                  } catch (error, st) {
                                    debugPrint('Erreur lors de la complétion de la réservation : $error\n$st');
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Erreur : $error'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    }
                                  }
                                }
                              },
                              icon: const Icon(Icons.check_circle_outline),
                              label: const Text('Marquer comme terminée'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                              ),
                            ),
                          ),
                          if (!canComplete) ...[
                            const SizedBox(height: 6),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.0),
                              child: Text(
                                'La réservation ne peut être terminée que durant son service ou après celui-ci',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ],

                        const SizedBox(height: 12),

                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final isConfirmedAction = await _showConfirmDialog(context, 'annuler');
                              if (isConfirmedAction && context.mounted) {
                                try {
                                  await ref.read(managerStateProvider.notifier).cancelReservation(widget.reservationId);

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('La réservation a été annulée avec succès'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                    _refreshData();
                                  }
                                } catch (error, st) {
                                  debugPrint('Erreur lors de l\'annulation de la réservation : $error\n$st');
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Erreur : $error'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                }
                              }
                            },
                            icon: Icon(Icons.cancel, color: theme.colorScheme.primary),
                            label: Text(
                              'Annuler',
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: theme.colorScheme.primary, width: 1.2),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusChip(String status) {
    Color color = Colors.grey;
    String label = status;
    switch (status) {
      case 'pending':
        color = Colors.orange;
        label = 'En attente';
        break;
      case 'confirmed':
        color = Colors.green;
        label = 'Confirmée';
        break;
      case 'completed':
        color = Colors.blue;
        label = 'Terminée';
        break;
      case 'cancelled':
        color = Colors.red;
        label = 'Annulée';
        break;
    }
    return Chip(
        label: Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: color,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: const BorderSide(color: Colors.transparent),
        ),
        padding: EdgeInsets.zero
    );
  }
}