import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prbd_2526_g01/models/reservation.dart';
import 'package:prbd_2526_g01/models/restaurant_table.dart';
import 'package:prbd_2526_g01/providers/manager_provider.dart';

class AssignTablesPage extends ConsumerStatefulWidget {
  final int reservationId;

  const AssignTablesPage({
    super.key,
    required this.reservationId,
  });

  @override
  ConsumerState<AssignTablesPage> createState() => _AssignTablesPageState();
}

class _AssignTablesPageState extends ConsumerState<AssignTablesPage> {
  final List<int> _selectedTableIds = [];
  bool _isInitialized = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final simulatedTime = DateTime(2024, 12, 4, 16, 0);

    return FutureBuilder<List<dynamic>>(
      future: Future.wait([
        ref.read(managerStateProvider.notifier).getReservation(widget.reservationId),
        ref.read(managerStateProvider.notifier).getTablesAvailable(widget.reservationId),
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
        final allTables = snapshot.data![1] as List<RestaurantTable>;
        final currentTables = snapshot.data![2] as List<RestaurantTable>;

        if (reservation == null) {
          return const Scaffold(body: Center(child: Text('Réservation introuvable.')));
        }

        if (allTables.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Assigner des tables')),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'Aucune table n\'est configurée pour ce restaurant.',
                  style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        if (!_isInitialized) {
          _selectedTableIds.addAll(currentTables.map((t) => t.id));
          _isInitialized = true;
        }

        int totalCapacitySelected = 0;
        for (var tableId in _selectedTableIds) {
          final foundTable = allTables.firstWhere((t) => t.id == tableId);
          totalCapacitySelected += foundTable.capacity;
        }

        final bool isCapacitySufficient = totalCapacitySelected >= reservation.numberOfGuests;
        final dateStr = DateFormat('dd/MM/yyyy', 'fr_FR').format(reservation.datetime);
        final heureStr = DateFormat('HH:mm', 'fr_FR').format(reservation.datetime);

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const Text('Assigner des tables'),
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: 'Rafraîchir les données',
                onPressed: () {
                  _isInitialized = false;
                  _selectedTableIds.clear();
                  setState(() {});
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
                  child: Text(
                    DateFormat('EEEE dd/MM/yyyy HH:mm', 'fr_FR').format(simulatedTime),
                    style: TextStyle(fontSize: 10, color: Colors.grey[400]),
                  ),
                ),
              ),
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Réservation',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text('${reservation.numberOfGuests} convives', style: const TextStyle(fontSize: 16)),
                            Text('$dateStr à $heureStr', style: TextStyle(color: Colors.grey[600])),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Card(
                    color: isCapacitySufficient ? Colors.green.shade50 : Colors.orange.shade50,
                    shape: RoundedRectangleBorder(
                      side: BorderSide(color: isCapacitySufficient ? Colors.green : Colors.orange, width: 1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Icon(
                            isCapacitySufficient ? Icons.check_circle : Icons.warning_amber_rounded,
                            color: isCapacitySufficient ? Colors.green[700] : Colors.orange[800],
                            size: 28,
                          ),
                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Capacité totale : $totalCapacitySelected places',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isCapacitySufficient
                                      ? '✓ Capacité suffisante pour ${reservation.numberOfGuests} convives'
                                      : '⚠ Places insuffisantes (il manque ${reservation.numberOfGuests - totalCapacitySelected} places)',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isCapacitySufficient ? Colors.green[700] : Colors.orange[900],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(16.0, 20.0, 16.0, 8.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Sélectionnez les tables disponibles',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),

                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    itemCount: allTables.length,
                    itemBuilder: (context, index) {
                      final table = allTables[index];
                      final isSelected = _selectedTableIds.contains(table.id);

                      if (table.isOccupied) {
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          color: Colors.grey.shade100,
                          child: CheckboxListTile(
                            value: false,
                            onChanged: null,
                            title: Text(
                              'Table ${table.tableNumber}',
                              style: TextStyle(color: Colors.grey.shade500, decoration: TextDecoration.lineThrough),
                            ),
                            subtitle: Text('Occupée pour ce service', style: TextStyle(color: Colors.red.shade300)),
                            secondary: Icon(Icons.table_restaurant, color: Colors.grey.shade400),
                          ),
                        );
                      }

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: CheckboxListTile(
                          value: isSelected,
                          onChanged: (bool? checked) {
                            setState(() {
                              if (checked == true) {
                                _selectedTableIds.add(table.id);
                              } else {
                                _selectedTableIds.remove(table.id);
                              }
                            });
                          },
                          title: Text('Table ${table.tableNumber}', style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('Capacité : ${table.capacity} personnes'),
                          secondary: Icon(Icons.table_restaurant, color: isSelected ? theme.colorScheme.primary : Colors.grey),
                        ),
                      );
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: !isCapacitySufficient
                          ? null
                          : () async {
                        try {
                          await ref.read(managerStateProvider.notifier).confirmAndAssignTables(
                            widget.reservationId,
                            _selectedTableIds,
                          );

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Réservation confirmée avec succès !'),
                                backgroundColor: Colors.green,
                              ),
                            );

                            Navigator.of(context).pop();
                            Navigator.of(context).pop();
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Erreur : $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 2,
                      ),
                      child: const Text(
                        'Confirmer la réservation',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}