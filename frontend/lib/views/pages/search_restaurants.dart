import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prbd_2526_g01/models/restaurant.dart'; // Import de ton modèle Restaurant
import 'package:prbd_2526_g01/providers/client_provider.dart';
import 'package:prbd_2526_g01/views/pages/restaurant_details.dart';

class SearchRestaurantsPage extends ConsumerStatefulWidget {
  const SearchRestaurantsPage({super.key});

  @override
  ConsumerState<SearchRestaurantsPage> createState() => _SearchRestaurantsPageState();
}

class _SearchRestaurantsPageState extends ConsumerState<SearchRestaurantsPage> {
  static const int _maxRestaurantsLimit = 4;

  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  List<Restaurant> _allFetchedRestaurants = [];
  bool _isLoading = false;
  String _errorMessage = '';

  final DateTime _simulatedTime = DateTime(2024, 12, 4, 16, 0);

  @override
  void initState() {
    super.initState();
    _searchController.text = "";
    _executeSearch(_searchController.text);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      _executeSearch(query);
    });
  }

  Future<void> _executeSearch(String query) async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final results = await ref.read(clientStateProvider.notifier).getSearchRestaurants(query);
      setState(() {
        _allFetchedRestaurants = results;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final bool showWarningBandeau = _allFetchedRestaurants.length > _maxRestaurantsLimit;
    final displayedRestaurants = _allFetchedRestaurants.take(_maxRestaurantsLimit).toList();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Rechercher un restaurant'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Rafraîchir les données',
            onPressed: () {
              ref.invalidate(clientStateProvider);
              _executeSearch(_searchController.text);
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
              child: Tooltip(
                message: 'Date/heure simulée utilisée pour les tests.\nCliquez pour modifier.',
                child: Text(
                  DateFormat('EEEE dd/MM/yyyy HH:mm', 'fr_FR').format(_simulatedTime),
                  style: TextStyle(fontSize: 10, color: Colors.grey[400], fontWeight: FontWeight.normal),
                ),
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
              child: TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Rechercher par nom, ville...',
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: _onSearchChanged,
              ),
            ),

            if (showWarningBandeau)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                color: Colors.orange.shade50,
                child: Row(
                  children: [
                    Icon(Icons.info_outline, size: 20, color: Colors.orange.shade800),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Trop de résultats trouvés. Veuillez affiner votre recherche pour voir plus de restaurants.',
                        style: TextStyle(fontSize: 13, color: Colors.orange.shade900, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),

            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage.isNotEmpty
                  ? Center(child: Text(_errorMessage, style: const TextStyle(color: Colors.red)))
                  : displayedRestaurants.isEmpty
                  ? const Center(child: Text('Aucun restaurant ne correspond à votre recherche.'))
                  : ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: displayedRestaurants.length,
                itemBuilder: (context, index) {
                  final res = displayedRestaurants[index];

                  String lastResStr = "Aucune réservation récente";
                  if (res.lastReservationDatetime != null) {
                    lastResStr = "Dernière réservation: ${DateFormat('E dd/MM/yyyy', 'fr_FR').format(res.lastReservationDatetime!)}";
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 8.0),
                    child: ListTile(
                      leading: const Icon(Icons.restaurant, size: 40),
                      title: Text(res.name),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.location_on, size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(res.city),
                              const SizedBox(width: 12),
                              const Icon(Icons.star, size: 14, color: Colors.amber),
                              const SizedBox(width: 2),
                              Text(
                                res.rating?.toString() ?? 'N/A',
                                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                '€' * res.priceRange,
                                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.access_time, size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(
                                lastResStr,
                                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                              ),
                            ],
                          ),
                          if (res.hasPendingReservations) ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.pending, size: 14, color: Colors.orange),
                                const SizedBox(width: 4),
                                Text(
                                  '${res.pendingResCount} demande${res.pendingResCount > 1 ? 's' : ''} en attente',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.orange,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ]
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RestaurantDetailsPage(restaurantId: res.id),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}