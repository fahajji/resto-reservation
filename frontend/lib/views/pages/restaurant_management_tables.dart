import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prbd_2526_g01/core/services/table_api.dart';
import 'package:prbd_2526_g01/models/restaurant_table.dart';
import 'package:prbd_2526_g01/views/pages/edit_table.dart';
import 'package:prbd_2526_g01/views/widgets/manager_bottom_navbar.dart';
import 'package:prbd_2526_g01/views/widgets/simulated_time_banner.dart';

class RestaurantManagementTablesPage extends ConsumerStatefulWidget {
  final int restaurantId;
  final String restaurantName;

  const RestaurantManagementTablesPage({
    super.key,
    required this.restaurantId,
    required this.restaurantName,
  });

  @override
  ConsumerState<RestaurantManagementTablesPage> createState() => _RestaurantManagementTablesPage();
}

class _RestaurantManagementTablesPage extends ConsumerState<RestaurantManagementTablesPage> {
  late Future<List<RestaurantTable>> _tablesFuture;

  @override
  void initState() {
    super.initState();
    _refreshTables();
  }

  void _refreshTables() {
    setState(() {
      _tablesFuture = TableApi.fetchRestaurantTables(widget.restaurantId);
    });
  }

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
            onPressed: _refreshTables,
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
        child: FutureBuilder<List<RestaurantTable>>(
          future: _tablesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Erreur : ${snapshot.error}',
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              );
            }

            final tables = snapshot.data ?? [];

            return Stack(
              children: [
                if (tables.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Text(
                        'Aucune table configurée.\nCliquez sur le bouton + pour en ajouter une.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ),
                  ),

                if (tables.isNotEmpty)
                  ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: tables.length,
                    itemBuilder: (context, index) {
                      final table = tables[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 16),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            children: [
                              const Icon(Icons.table_restaurant, size: 40),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Table ${table.tableNumber}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.people, size: 16),
                                        const SizedBox(width: 4),
                                        Text(
                                          '${table.capacity} personnes',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => EditTablePage(
                                        tableId: table.id,
                                        restaurantId: widget.restaurantId,
                                      ),
                                    ),
                                  ).then((_) => _refreshTables());
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                Positioned(
                  bottom: 16,
                  right: 16,
                  child: FloatingActionButton(
                    heroTag: 'tables_fab',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => EditTablePage(
                              tableId: null,
                              restaurantId: widget.restaurantId,
                          ),
                        ),
                      ).then((_) => _refreshTables());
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
        currentIndex: 2,
        restaurantId: widget.restaurantId,
        restaurantName: widget.restaurantName,
      ),
    );
  }
}