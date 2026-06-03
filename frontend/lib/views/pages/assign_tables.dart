import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prbd_2526_g01/models/reservation.dart';
import 'package:prbd_2526_g01/models/restaurant_table.dart';
import 'package:prbd_2526_g01/providers/manager_provider.dart';
import 'package:prbd_2526_g01/views/widgets/simulated_time_banner.dart';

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

  Reservation? _reservation;
  List<RestaurantTable> _allTables = [];
  List<RestaurantTable> _currentTables = [];

  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final results = await Future.wait([
        ref.read(managerStateProvider.notifier).getReservation(widget.reservationId),
        ref.read(managerStateProvider.notifier).getTablesAvailable(widget.reservationId),
        ref.read(managerStateProvider.notifier).getTablesForReservation(widget.reservationId),
      ]);

      setState(() {
        _reservation = results[0] as Reservation?;
        _allTables = results[1] as List<RestaurantTable>;
        _currentTables = results[2] as List<RestaurantTable>;

        _selectedTableIds.clear();
        _selectedTableIds.addAll(_currentTables.map((t) => t.id));

        _isLoading = false;
      });
    } catch (e, st) {
      debugPrint('$e\n$st');
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception: ', '');
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Text('Erreur : $_errorMessage', style: const TextStyle(color: Colors.red)),
        ),
      );
    }

    if (_reservation == null) {
      return const Scaffold(body: Center(child: Text('Réservation introuvable.')));
    }

    if (_allTables.isEmpty) {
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

    int totalCapacitySelected = 0;
    for (var id in _selectedTableIds) {
      final foundTable = _allTables.firstWhere(
            (t) => t.id == id,
        orElse: () => _currentTables.firstWhere((t) => t.id == id),
      );
      totalCapacitySelected += foundTable.capacity;
    }

    final bool isCapacitySufficient = totalCapacitySelected >= _reservation!.numberOfGuests;
    final dateStr = DateFormat('dd/MM/yyyy', 'fr_FR').format(_reservation!.datetime);
    final heureStr = DateFormat('HH:mm', 'fr_FR').format(_reservation!.datetime);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            final navigator = Navigator.of(context);
            navigator.pop();
            navigator.pop();
          },
        ),
        title: const Text('Assigner des tables'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Rafraîchir les données',
            onPressed: () {
              setState(() => _isLoading = true);
              _loadInitialData();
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
              padding: const EdgeInsets.all(16.0),
              child: Center(
                child: Card(
                  elevation: 0,
                  color: const Color(0xFFF4F6F9),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: Colors.grey.shade200, width: 1),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 16.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          'Réservation',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text('${_reservation!.numberOfGuests} convives', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 2),
                        Text('$dateStr à $heureStr', style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (_selectedTableIds.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Card(
                  color: isCapacitySufficient ? Colors.green.shade50 : const Color(0xFFFFF7E6),
                  shape: RoundedRectangleBorder(
                    side: BorderSide(
                      color: isCapacitySufficient ? Colors.green : const Color(0xFFFFD591),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          isCapacitySufficient ? Icons.check_circle : Icons.warning_rounded,
                          color: isCapacitySufficient ? Colors.green[700] : Colors.orange,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Capacité totale: $totalCapacitySelected places',
                                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isCapacitySufficient
                                    ? '✓ Capacité suffisante pour ${_reservation!.numberOfGuests} convives'
                                    : '⚠ Capacité insuffisante: $totalCapacitySelected places pour ${_reservation!.numberOfGuests} convives',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isCapacitySufficient ? Colors.green[700] : Colors.orange.shade900,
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
              padding: const EdgeInsets.all(16.0),
              child: Align(
                alignment: Alignment.center,
                child: const Text(
                  'Sélectionnez les tables disponibles',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                itemCount: _allTables.length,
                itemBuilder: (context, index) {
                  final table = _allTables[index];
                  final isSelected = _selectedTableIds.contains(table.id);

                  if (table.isOccupied) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      color: Colors.grey.shade100,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: Colors.grey.shade200, width: 1),
                      ),
                      child: CheckboxListTile(
                        value: false,
                        onChanged: null,
                        title: Text(
                          'Table ${table.tableNumber}',
                          style: TextStyle(
                            color: Colors.grey.shade500,
                            decoration: TextDecoration.lineThrough,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          'Occupée pour ce service',
                          style: TextStyle(color: Colors.red.shade400, fontWeight: FontWeight.w500),
                        ),
                        secondary: Icon(Icons.table_restaurant, color: Colors.grey.shade400),
                      ),
                    );
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                      side: BorderSide(color: Colors.grey.shade200, width: 1),
                    ),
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
                      secondary: Icon(
                        Icons.table_restaurant,
                        color: isSelected ? theme.colorScheme.primary : Colors.grey.shade600,
                      ),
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
                            content: Text('Réservation confirmée avec les tables assignées'),
                            backgroundColor: Colors.green,
                          ),
                        );

                        ref.invalidate(managerStateProvider);

                        Navigator.of(context).pop();
                        Navigator.of(context).pop();
                      }
                    } catch (e) {
                      if (context.mounted) {
                        final cleanMessage = e.toString().replaceAll('Exception: ', '');

                        ScaffoldMessenger.of(context).clearSnackBars();

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                const Icon(Icons.error_outline, color: Colors.white),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    cleanMessage,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            backgroundColor: Colors.red.shade700,
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 4),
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
  }
}