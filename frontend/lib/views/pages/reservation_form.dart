import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prbd_2526_g01/models/restaurant.dart';
import 'package:prbd_2526_g01/providers/client_provider.dart';

class ReservationFormPage extends ConsumerStatefulWidget {
  final Restaurant restaurant; 

  const ReservationFormPage({
    super.key,
    required this.restaurant,
  });

  @override
  ConsumerState<ReservationFormPage> createState() => _ReservationFormState();
}

class _ReservationFormState extends ConsumerState<ReservationFormPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _specialRequestsController = TextEditingController();

  late DateTime _selectedDate;
  int _numGuests = 2;
  String? _selectedSlot;

  List<Map<String, dynamic>> _availableSlots = [];
  bool _isLoadingSlots = false;
  bool _isClosedThisDay = false;
  bool _isAlreadyBookedThisDay = false;
  bool _isOverbooking = false;

  Timer? _debounceTimer;

  final DateTime _simulatedTime = DateTime(2024, 12, 4, 16, 0);

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime(_simulatedTime.year, _simulatedTime.month, _simulatedTime.day);
    _checkSlots();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _specialRequestsController.dispose();
    super.dispose();
  }

  Future<void> _checkSlots() async {
    setState(() {
      _isLoadingSlots = true;
      _isOverbooking = false;
    });

    try {
      final slots = await ref.read(clientStateProvider.notifier).loadAvailableSlots(
        restaurantId: widget.restaurant.id,
        date: _selectedDate,
        numGuests: _numGuests,
      );

      setState(() {
        _availableSlots = slots;

        if (_availableSlots.isEmpty) {
          _isClosedThisDay = true;
          _isAlreadyBookedThisDay = false;
          _selectedSlot = null;
        } else {
          _isClosedThisDay = false;

          _isAlreadyBookedThisDay = _availableSlots.every((s) => s['reason'] == 'ALREADY_BOOKED');

          final firstFreeSlot = _availableSlots.firstWhere(
                (s) => s['is_available'] == true,
            orElse: () => {},
          );

          if (firstFreeSlot.isNotEmpty) {
            _selectedSlot = firstFreeSlot['slot_time'] as String;
          } else {
            _selectedSlot = null;
            if (!_isAlreadyBookedThisDay) _isOverbooking = true;
          }
        }
      });
    } catch (e) {
      debugPrint('Erreur lors du chargement des créneaux: $e');
    } finally {
      setState(() {
        _isLoadingSlots = false;
      });
    }
  }

  void _onGuestsChanged(int delta) {
    final newValue = _numGuests + delta;
    if (newValue < 1 || newValue > 20) return;

    setState(() {
      _numGuests = newValue;
    });

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 800), () {
      _checkSlots();
    });
  }

  void _changeDay(int days) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: days));
    });
    _checkSlots();
  }

  Future<void> _submitReservation() async {
    if (_selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner un créneau horaire.')),
      );
      return;
    }

    final timeParts = _selectedSlot!.split(':');
    final finalDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      int.parse(timeParts[0]),
      int.parse(timeParts[1]),
    );

    try {
      final success = await ref.read(clientStateProvider.notifier).saveReservation(
        restaurantId: widget.restaurant.id,
        dateTime: finalDateTime,
        numGuests: _numGuests,
        specialRequests: _specialRequestsController.text.trim(),
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Réservation créée avec succès ! 🎉'),
            backgroundColor: Colors.green,
          ),
        );

        ref.invalidate(clientStateProvider);
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red),
        );
      }
    }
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
        title: const Text('Nouvelle réservation'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Rafraîchir les données',
            onPressed: _checkSlots,
          ),
        ],
        elevation: 2,
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        flexibleSpace: Align(
          alignment: Alignment.topCenter,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.only(top: 2.0),
              child: Text(
                DateFormat('EEEE dd/MM/yyyy HH:mm', 'fr_FR').format(_simulatedTime),
                style: TextStyle(fontSize: 10, color: Colors.grey[400]),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.restaurant.name,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_today, color: Colors.black54),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Date', style: TextStyle(fontWeight: FontWeight.w500)),
                                Text(
                                  DateFormat('EEEE d/MM/yyyy', 'fr_FR').format(_selectedDate),
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: () => _changeDay(-1),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => _changeDay(1),
                    ),
                  ],
                ),
                const Divider(height: 32),

                if (_isClosedThisDay)
                  _buildAlertBox('Le restaurant est fermé ce jour-là.', Colors.orange)
                else if (_isAlreadyBookedThisDay)
                  _buildAlertBox('Vous avez déjà une réservation couvrant tous les services de ce jour.', Colors.blue),

                const SizedBox(height: 16),
                const Text(
                  'Créneaux disponibles',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),

                if (_isLoadingSlots)
                  const Center(child: Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()))
                else if (_availableSlots.isEmpty || _isAlreadyBookedThisDay)
                  Text('Aucun créneau disponible pour cette journée.', style: TextStyle(color: Colors.grey[600], fontSize: 13))
                else
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: _availableSlots.map((slot) {
                      final String timeLabel = (slot['slot_time'] as String).substring(0, 5);
                      final bool isAvailable = slot['is_available'] as bool;
                      final bool isSelected = _selectedSlot == slot['slot_time'];

                      return InkWell(
                        onTap: isAvailable ? () => setState(() => _selectedSlot = slot['slot_time']) : null,
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: 80,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? theme.colorScheme.primary
                                : (!isAvailable ? Colors.grey[200] : theme.colorScheme.surface),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? theme.colorScheme.primary : theme.colorScheme.outline.withOpacity(0.5),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              timeLabel,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : (!isAvailable ? Colors.grey[400] : theme.colorScheme.onSurface),
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                decoration: !isAvailable ? TextDecoration.lineThrough : null,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                const Divider(height: 48),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.people, color: Colors.black54),
                  title: const Text('Nombre de convives', style: TextStyle(fontWeight: FontWeight.w500)),
                  subtitle: Text('$_numGuests', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => _onGuestsChanged(-1),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => _onGuestsChanged(1),
                      ),
                    ],
                  ),
                ),

                if (_isOverbooking)
                  Padding(
                    padding: const EdgeInsets.only(top: 16.0),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade300),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.warning_amber_rounded, color: Colors.red.shade700),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Surréservation (capacité)',
                                  style: TextStyle(color: Colors.red.shade900, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'La capacité du restaurant pour ce créneau est insuffisante pour les $_numGuests convives demandés.',
                            style: TextStyle(fontSize: 13, color: Colors.red.shade900),
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 24),

                TextFormField(
                  controller: _specialRequestsController,
                  decoration: const InputDecoration(
                    labelText: 'Demandes spéciales (optionnel)',
                    border: OutlineInputBorder(),
                    hintText: 'Allergies, préférences de table...',
                  ),
                  maxLines: 3,
                ),

                const SizedBox(height: 32),

                ElevatedButton.icon(
                  onPressed: (_selectedSlot == null || _isLoadingSlots) ? null : _submitReservation,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    elevation: 2,
                  ),
                  icon: const Icon(Icons.restaurant_menu),
                  label: const Text('Créer la réservation', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildAlertBox(String message, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}