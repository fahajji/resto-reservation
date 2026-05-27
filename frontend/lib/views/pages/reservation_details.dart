import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prbd_2526_g01/models/reservation.dart';
import 'package:prbd_2526_g01/providers/client_provider.dart';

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
  DateTime _simulatedTime = DateTime(2024, 12, 4, 16, 0);

  @override
  void initState() {
    super.initState();
    _loadReservation();
  }

  void _loadReservation() {
    _reservationFuture = ref.read(clientStateProvider.notifier).getReservation(widget.reservationId);
  }

  void _showSimulatedTimeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier le temps simulé', textAlign: TextAlign.center),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Date'),
              subtitle: Text(DateFormat('dd/MM/yyyy').format(_simulatedTime)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final pickedDate = await showDatePicker(
                  context: context,
                  initialDate: _simulatedTime,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                );
                if (pickedDate != null) {
                  setState(() {
                    _simulatedTime = DateTime(
                      pickedDate.year,
                      pickedDate.month,
                      pickedDate.day,
                      _simulatedTime.hour,
                      _simulatedTime.minute,
                    );
                  });
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Heure'),
              subtitle: Text(DateFormat('HH:mm').format(_simulatedTime)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final pickedTime = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay.fromDateTime(_simulatedTime),
                );
                if (pickedTime != null) {
                  setState(() {
                    _simulatedTime = DateTime(
                      _simulatedTime.year,
                      _simulatedTime.month,
                      _simulatedTime.day,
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
            onPressed: () {
              // Optionnel : vider ou remettre par défaut
              Navigator.of(context).pop();
            },
            child: const Text('Effacer (null)'),
          ),
          ElevatedButton(
            onPressed: () {
              // 💡 Ici tu appliqueras le changement vers ton backend/provider global si nécessaire
              Navigator.of(context).pop();
            },
            child: const Text('Valider'),
          ),
        ],
      ),
    );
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

        // 💡 Booléen pour masquer les boutons si 'completed' ou 'cancelled'
        final isEditable = reservation.status != 'completed' && reservation.status != 'cancelled';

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
            flexibleSpace: Align(
              alignment: Alignment.topCenter,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2.0),
                  child: InkWell( // 💡 Rend le texte cliquable pour modifier le temps
                    onTap: _showSimulatedTimeDialog,
                    child: Tooltip(
                      message: 'Date/heure simulée utilisée pour les tests.\nCliquez pour modifier.',
                      child: Text(
                        DateFormat('EEEE dd/MM/yyyy HH:mm', 'fr_FR').format(_simulatedTime),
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
                                child: Text(reservation.restaurantAddress, style: TextStyle(color: Colors.grey[600])),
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
                              Text('Nombre de convives: ${reservation.numberOfGuests}'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.info, size: 20),
                              const SizedBox(width: 8),
                              const Text('Statut: '),
                              _buildStatusChip(reservation.status), // 💡 Conservé uniquement le dynamique !
                            ],
                          ),
                          if (reservation.specialRequests != null && reservation.specialRequests!.trim().isNotEmpty) ...[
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
                  const SizedBox(height: 24),
                  // 💡 Condition : N'affiche les boutons QUE si la réservation est modifiable
                  if (isEditable)
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.edit),
                            label: const Text('Modifier'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.cancel),
                            label: const Text('Annuler'),
                          ),
                        ),
                      ],
                    ),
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