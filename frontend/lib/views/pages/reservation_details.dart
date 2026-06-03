import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prbd_2526_g01/models/reservation.dart';
import 'package:prbd_2526_g01/providers/client_provider.dart';
import 'package:prbd_2526_g01/providers/simulated_time_provider.dart';
import 'package:prbd_2526_g01/views/pages/reservation_edit.dart';
import 'package:prbd_2526_g01/views/widgets/simulated_time_banner.dart';

class ReservationDetailsPage extends ConsumerStatefulWidget {
  final int reservationId;

  const ReservationDetailsPage({
    super.key,
    required this.reservationId,
  });

  @override
  ConsumerState<ReservationDetailsPage> createState() => _ReservationDetailsPageState();
}

class _ReservationDetailsPageState extends ConsumerState<ReservationDetailsPage> {
  late Future<Reservation?> _reservationFuture;

  @override
  void initState() {
    super.initState();
    _loadReservation();
  }

  void _loadReservation() {
    _reservationFuture = ref.read(clientStateProvider.notifier).getReservation(widget.reservationId);
  }

  Future<void> _confirmAndCancelReservation(BuildContext context) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        title: const Text(
          'Annuler la réservation',
          style: TextStyle(fontWeight: FontWeight.w500, fontSize: 22),
        ),
        content: const Text(
          'Êtes-vous sûr de vouloir annuler cette réservation ?',
          style: TextStyle(fontSize: 15, height: 1.4),
        ),
        actionsPadding: const EdgeInsets.only(right: 16, bottom: 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(
              'Non',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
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
    );

    if (confirm != true) return;

    try {
      final success = await ref.read(clientStateProvider.notifier).cancelReservationClient(widget.reservationId);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Réservation annulée avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        setState(() {
          _loadReservation();
        });
      }
    } catch (e) {
      if (mounted) {
        String cleanMessage = e.toString().replaceAll('Exception: ', '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(cleanMessage), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FutureBuilder<Reservation?>(
      future: _reservationFuture,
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

        final reservation = snapshot.data;

        if (reservation == null) {
          return const Scaffold(
            body: Center(child: Text('Réservation introuvable.')),
          );
        }

        final dateStr = DateFormat('E dd/MM/yyyy', 'fr_FR').format(reservation.datetime);
        final heureStr = DateFormat('HH:mm', 'fr_FR').format(reservation.datetime);

        // 💡 STATUTS TERMINAUX : Annulée ou Terminée masquent entièrement la barre d'action
        final bool isTerminalStatus = reservation.status == 'cancelled' || reservation.status == 'completed';

        // Autorisation absolue pour les réservations actives (Marc et Bruno auront tous les deux accès)
        final bool canModify = !isTerminalStatus;
        final bool canCancel = !isTerminalStatus;

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const Text('Détails de la réservation'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Rafraîchir les données',
                onPressed: () {
                  ref.invalidate(clientStateProvider);
                  setState(() {
                    _loadReservation();
                  });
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
                          Row(
                            children: [
                              const Icon(Icons.restaurant),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  reservation.restaurantName,
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.location_on, size: 16, color: Colors.grey),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  '${reservation.restaurantAddress}, ${reservation.restaurantCity}',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.phone, size: 16, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(reservation.restaurantPhone, style: TextStyle(color: Colors.grey[600])),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Divider(),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today, size: 20),
                              const SizedBox(width: 8),
                              Text('Date: $dateStr'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.access_time, size: 20),
                              const SizedBox(width: 8),
                              Text('Heure: $heureStr'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.people, size: 20),
                              const SizedBox(width: 8),
                              Text('Nombre de convives: ${reservation.numberOfGuests} convives'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.info, size: 20),
                              const SizedBox(width: 8),
                              const Text('Statut: '),
                              _buildStatusChip(reservation.status),
                            ],
                          ),

                          if (reservation.specialRequests != null) ...[
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 8),
                            const Text('Demandes spéciales', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(reservation.specialRequests!, style: TextStyle(color: Colors.grey[700])),
                          ],
                        ],
                      ),
                    ),
                  ),

                  // 💡 Masquage total des boutons pour les statuts 'cancelled' et 'completed'
                  if (!isTerminalStatus) ...[
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: !canModify ? null : () async {
                              try {
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (context) => const Center(child: CircularProgressIndicator()),
                                );

                                final restaurant = await ref.read(clientStateProvider.notifier)
                                    .getRestaurantById(reservation.restaurant);

                                if (context.mounted) {
                                  Navigator.pop(context);

                                  if (restaurant != null) {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => ReservationEditPage(
                                          restaurant: restaurant,
                                          reservation: reservation,
                                        ),
                                      ),
                                    );

                                    setState(() {
                                      _loadReservation();
                                    });
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Impossible de récupérer les données du restaurant.')),
                                    );
                                  }
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red),
                                  );
                                }
                              }
                            },
                            icon: const Icon(Icons.edit),
                            label: const Text('Modifier'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: !canCancel ? null : () => _confirmAndCancelReservation(context),
                            icon: const Icon(Icons.cancel),
                            label: const Text('Annuler'),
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
      padding: EdgeInsets.zero,
    );
  }
}