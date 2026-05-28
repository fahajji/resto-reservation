import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prbd_2526_g01/models/reservation.dart';
import 'package:prbd_2526_g01/models/restaurant_table.dart';
import 'package:prbd_2526_g01/providers/manager_provider.dart';
import 'package:prbd_2526_g01/views/pages/assign_tables.dart';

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
  DateTime _simulatedTime = DateTime(2024, 12, 4, 16, 0);

  Future<bool> _showConfirmDialog(BuildContext context, String actionMessage) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmation'),
        content: Text('Êtes-vous sûr de vouloir $actionMessage cette réservation ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Non'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Oui, confirmer'),
          ),
        ],
      ),
    ) ?? false;
  }

  void _showSimulatedTimeDialog() {
    DateTime tempTime = _simulatedTime;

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
              onPressed: () {
                setState(() {
                  _simulatedTime = DateTime(2024, 12, 4, 16, 0);
                });
                Navigator.of(context).pop();
              },
              child: const Text('Effacer (Reset)'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _simulatedTime = tempTime;
                });
                Navigator.of(context).pop();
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

    return FutureBuilder<List<dynamic>>(
      future: Future.wait([
        ref.read(managerStateProvider.notifier).getReservation(widget.reservationId),
        ref.read(managerStateProvider.notifier).getTablesForReservation(widget.reservationId),
      ]),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text('Erreur : ${snapshot.error}', style: const TextStyle(color: Colors.red))),
          );
        }

        final reservation = snapshot.data![0] as Reservation?;
        final assignedTables = snapshot.data![1] as List<RestaurantTable>;

        if (reservation == null) {
          return const Scaffold(body: Center(child: Text('Réservation introuvable.')));
        }

        final dateStr = DateFormat('E dd/MM/yyyy', 'fr_FR').format(reservation.datetime);
        final heureStr = DateFormat('HH:mm', 'fr_FR').format(reservation.datetime);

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
                onPressed: () => setState(() {}),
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
                    onTap: _showSimulatedTimeDialog,
                    borderRadius: BorderRadius.circular(4),
                    child: Tooltip(
                      message: 'Date/heure simulée utilisée pour les tests.\nCliquez pour modifier.',
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                        child: Text(
                          // 💡 Utilise maintenant la vraie variable dynamique réactive !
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
                              Text('Nom: ${reservation.fullName}'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.email, size: 20, color: Colors.grey),
                              const SizedBox(width: 8),
                              Text('Email: ${reservation.email ?? 'Non renseigné'}'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.phone, size: 20, color: Colors.grey),
                              const SizedBox(width: 8),
                              Text(
                                'Téléphone: ${reservation.restaurantPhone ?? 'Non renseigné'}',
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
                                  reservation.restaurantName ?? '',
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

                  if (reservation.status == 'pending' && assignedTables.isEmpty) ...[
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
                        'Aucune table rattachée.',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                  ] else ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Column(
                          children: assignedTables.map((table) {
                            return ListTile(
                              leading: const Icon(Icons.table_restaurant),
                              title: Text('Table ${table.tableNumber}'),
                              trailing: Text(
                                '(${table.capacity} places)',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),

                  if (reservation.status == 'pending') ...[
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
                            setState(() {});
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
                  ] else if (reservation.status == 'confirmed') ...[
                    Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final isConfirmed = await _showConfirmDialog(context, 'marquer comme terminée');
                              if (isConfirmed && context.mounted) {
                                try {
                                  await ref.read(managerStateProvider.notifier).completeReservation(widget.reservationId);

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('La réservation a été marquée comme terminée.'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                    setState(() {});
                                  }
                                } catch (error) {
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
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final isConfirmed = await _showConfirmDialog(context, 'annuler');
                              if (isConfirmed && context.mounted) {
                                try {
                                  await ref.read(managerStateProvider.notifier).cancelReservation(widget.reservationId);

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('La réservation a été annulée avec succès.'),
                                        backgroundColor: Colors.green,
                                      ),
                                    );
                                    setState(() {});
                                  }
                                } catch (error) {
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
                            icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                            label: const Text('Annuler', style: TextStyle(color: Colors.red)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.red),
                              padding: const EdgeInsets.symmetric(vertical: 14),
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