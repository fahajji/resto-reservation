import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prbd_2526_g01/models/reservation.dart';
import 'package:prbd_2526_g01/providers/manager_provider.dart';

class ReservationDetailPage extends ConsumerStatefulWidget {
  final int reservationId;

  const ReservationDetailPage({
    super.key,
    required this.reservationId,
  });

  @override
  ConsumerState<ReservationDetailPage> createState() => _ReservationDetailPageState();
}

class _ReservationDetailPageState extends ConsumerState<ReservationDetailPage> {

  Future<bool> _showConfirmDialog(BuildContext context, String actionTitle) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Confirmer l\'action'),
        content: Text('Êtes-vous sûr de vouloir marquer cette réservation comme $actionTitle ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final simulatedTime = DateTime(2024, 12, 4, 16, 0);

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
            onPressed: () => setState(() {}),
          ),
        ],
        elevation: 2,
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
      ),
      body: FutureBuilder<Reservation?>(
        future: ref.read(managerStateProvider.notifier).getReservation(widget.reservationId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}', style: const TextStyle(color: Colors.red)));
          }

          final reservation = snapshot.data;
          if (reservation == null) {
            return const Center(child: Text('Réservation introuvable.'));
          }

          final dateStr = DateFormat('EEEE dd MMMM yyyy', 'fr_FR').format(reservation.datetime);
          final heureStr = DateFormat('HH:mm', 'fr_FR').format(reservation.datetime);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              reservation.restaurantName ?? 'Restaurant',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            _buildStatusChip(reservation.status),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          children: [
                            const Icon(Icons.calendar_month, color: Colors.blue),
                            const SizedBox(width: 8),
                            Text(dateStr, style: const TextStyle(fontSize: 16)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.access_time, color: Colors.blue),
                            const SizedBox(width: 8),
                            Text(heureStr, style: const TextStyle(fontSize: 16)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(Icons.people, color: Colors.blue),
                            const SizedBox(width: 8),
                            Text('${reservation.numberOfGuests} convives', style: const TextStyle(fontSize: 16)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                const Text('Informations Client', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(reservation.fullName ?? 'Client inconnu'),
                  subtitle: Text(reservation.email ?? ''),
                ),
                const SizedBox(height: 16),

                if (reservation.specialRequests != null && reservation.specialRequests!.trim().isNotEmpty) ...[
                  const Text('Demandes spéciales', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Card(
                    color: Colors.amber[50],
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.comment, color: Colors.amber),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              reservation.specialRequests!,
                              style: const TextStyle(fontSize: 15, fontStyle: FontStyle.italic),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                const Divider(),
                const SizedBox(height: 8),

                if (reservation.status == 'pending') ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.table_restaurant),
                      label: const Text('Confirmer & Attribuer des tables'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                      },
                    ),
                  ),
                ] else if (reservation.status == 'confirmed') ...[
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.cancel, color: Colors.red),
                          label: const Text('Annuler', style: TextStyle(color: Colors.red)),
                          onPressed: () async {
                            final confirmed = await _showConfirmDialog(context, 'ANNULÉE');
                            if (confirmed) {
                              // TODO: Envoyer la mise à jour d'annulation au serveur
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.check),
                          label: const Text('Terminer'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () async {
                            final confirmed = await _showConfirmDialog(context, 'TERMINÉE');
                            if (confirmed) {
                              // TODO: Envoyer la mise à jour de complétion au serveur
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color = Colors.grey;
    String label = status;

    switch (status) {
      case 'pending': color = Colors.orange; label = 'En attente'; break;
      case 'confirmed': color = Colors.green; label = 'Confirmée'; break;
      case 'completed': color = Colors.blue; label = 'Terminée'; break;
      case 'cancelled': color = Colors.red; label = 'Annulée'; break;
    }

    return Chip(
      label: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      backgroundColor: color,
      padding: EdgeInsets.zero,
    );
  }
}