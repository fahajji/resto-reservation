import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prbd_2526_g01/models/reservation.dart';
import 'package:prbd_2526_g01/models/restaurant.dart';
import 'package:prbd_2526_g01/providers/client_provider.dart';
import 'package:prbd_2526_g01/providers/simulated_time_provider.dart';
import 'package:prbd_2526_g01/views/widgets/simulated_time_banner.dart';

class ReservationEditPage extends ConsumerStatefulWidget {
  final Restaurant restaurant;
  final Reservation reservation;

  const ReservationEditPage({
    super.key,
    required this.restaurant,
    required this.reservation,
  });

  @override
  ConsumerState<ReservationEditPage> createState() => _ReservationEditState();
}

class _ReservationEditState extends ConsumerState<ReservationEditPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _specialRequestsController = TextEditingController();

  late DateTime _selectedDate;
  late int _numGuests;
  String? _selectedSlot;
  bool _isSlotOverbooked = false;

  late Future<List<Map<String, dynamic>>> _slotsFuture;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();

    _selectedDate = DateTime(
      widget.reservation.datetime.year,
      widget.reservation.datetime.month,
      widget.reservation.datetime.day,
    );
    _numGuests = widget.reservation.numberOfGuests;
    _specialRequestsController.text = widget.reservation.specialRequests ?? '';

    _selectedSlot = DateFormat('HH:mm:ss').format(widget.reservation.datetime);

    _refreshSlots();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _specialRequestsController.dispose();
    super.dispose();
  }

  void _refreshSlots({bool keepSelectedSlot = true}) {
    setState(() {
      if (!keepSelectedSlot) {
        _selectedSlot = null;
        _isSlotOverbooked = false;
      }
      _slotsFuture = ref.read(clientStateProvider.notifier).loadAvailableSlots(
        restaurantId: widget.restaurant.id,
        date: _selectedDate,
        numGuests: _numGuests,
      );
    });
  }

  Future<void> _selectDateViaCalendar(BuildContext context) async {
    final globalSimulatedTime = ref.read(referenceTimeProvider);
    final minDate = DateTime(globalSimulatedTime.year, globalSimulatedTime.month, globalSimulatedTime.day);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(minDate) ? minDate : _selectedDate,
      firstDate: minDate,
      lastDate: DateTime(globalSimulatedTime.year + 2),
      locale: const Locale('fr', 'FR'),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
      });
      _refreshSlots(keepSelectedSlot: false); // Reset le créneau si la date change
    }
  }

  void _onGuestsChanged(int delta) {
    final newValue = _numGuests + delta;
    if (newValue < 1 || newValue > 20) return;

    setState(() {
      _numGuests = newValue;
    });

    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      _refreshSlots(keepSelectedSlot: true);
    });
  }

  void _changeDay(int days) {
    final globalSimulatedTime = ref.read(referenceTimeProvider);
    final minDate = DateTime(globalSimulatedTime.year, globalSimulatedTime.month, globalSimulatedTime.day);
    final newDate = _selectedDate.add(Duration(days: days));

    if (newDate.isBefore(minDate)) return;

    setState(() {
      _selectedDate = newDate;
    });
    _refreshSlots(keepSelectedSlot: false);
  }

  bool _isMinDate() {
    final globalSimulatedTime = ref.read(referenceTimeProvider);
    final minDate = DateTime(globalSimulatedTime.year, globalSimulatedTime.month, globalSimulatedTime.day);
    return !_selectedDate.isAfter(minDate);
  }

  Future<void> _submitUpdate() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_selectedSlot == null) return;

    final globalSimulatedTime = ref.read(referenceTimeProvider);

    if (widget.reservation.status == 'confirmed' && widget.reservation.datetime.isAfter(globalSimulatedTime)) {
      final bool? proceed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          title: const Text(
            'Modifier une réservation confirmée',
            style: TextStyle(fontWeight: FontWeight.w500, fontSize: 20),
          ),
          content: const Text(
            'Cette réservation est confirmée. La modifier la remettra en attente et les tables associées seront libérées. Souhaitez-vous continuer ?',
            style: TextStyle(fontSize: 15, height: 1.4),
          ),
          actionsPadding: const EdgeInsets.only(right: 16, bottom: 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text(
                'Annuler',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Continuer',
                style: TextStyle(
                  color: Color(0xFFFF4D4F),
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );

      if (proceed != true) return;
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
      final success = await ref.read(clientStateProvider.notifier).editReservation(
        reservationId: widget.reservation.id,
        dateTime: finalDateTime,
        numGuests: _numGuests,
        specialRequests: _specialRequestsController.text.trim(),
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Réservation modifiée avec succès !'),
            backgroundColor: Colors.green,
          ),
        );

        ref.invalidate(clientStateProvider);

        Navigator.pop(context);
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

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Modifier la réservation'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Rafraîchir les données',
            onPressed: () => _refreshSlots(keepSelectedSlot: true),
          ),
        ],
        elevation: 2,
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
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
                      child: InkWell(
                        onTap: () => _selectDateViaCalendar(context),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.0),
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
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.remove),
                      onPressed: _isMinDate() ? null : () => _changeDay(-1),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () => _changeDay(1),
                    ),
                  ],
                ),
                const Divider(height: 32),

                FutureBuilder<List<Map<String, dynamic>>>(
                  future: _slotsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24.0),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Text(
                        'Erreur de chargement des créneaux',
                        style: TextStyle(color: theme.colorScheme.error),
                      );
                    }

                    final slots = snapshot.data ?? [];

                    if (slots.isEmpty) {
                      final int dayOfWeek = _selectedDate.weekday;
                      final hasServices = widget.restaurant.services.any((s) => s.dayOfWeek == dayOfWeek);

                      if (!hasServices) {
                        return _buildAlertBox('Le restaurant est fermé ce jour-là.', Colors.orange);
                      } else {
                        return _buildAlertBox('Vous avez déjà une réservation couvrant tous les services de ce jour.', Colors.blue);
                      }
                    }

                    bool currentSlotIsOverbooked = false;
                    if (_selectedSlot != null) {
                      final currentSlotData = slots.firstWhere(
                            (s) => (s['slot_time'] as String).substring(0, 5) == _selectedSlot!.substring(0, 5),
                        orElse: () => <String, dynamic>{},
                      );
                      if (currentSlotData.isNotEmpty && currentSlotData['is_available'] == false) {
                        currentSlotIsOverbooked = true;
                      }
                    }

                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted && _isSlotOverbooked != currentSlotIsOverbooked) {
                        setState(() {
                          _isSlotOverbooked = currentSlotIsOverbooked;
                        });
                      }
                    });

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Créneaux disponibles',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8.0,
                          runSpacing: 8.0,
                          children: slots.map((slot) {
                            final String timeLabel = (slot['slot_time'] as String).substring(0, 5);
                            final bool isSelected = _selectedSlot != null && _selectedSlot!.startsWith(timeLabel);

                            return InkWell(
                              onTap: () => setState(() => _selectedSlot = slot['slot_time']),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                width: 80,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected ? theme.colorScheme.primary : theme.colorScheme.outline.withOpacity(0.5),
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    timeLabel,
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        if (_isSlotOverbooked) _buildOverbookingAlert(),
                      ],
                    );
                  },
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
                        onPressed: _numGuests <= 1 ? null : () => _onGuestsChanged(-1),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => _onGuestsChanged(1),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                TextFormField(
                  controller: _specialRequestsController,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  decoration: const InputDecoration(
                    labelText: 'Demandes spéciales (optionnel)',
                    border: OutlineInputBorder(),
                    hintText: 'Allergies, préférences de table...',
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value != null && value.trim().isNotEmpty && value.trim().length < 10) {
                      return 'Les demandes spéciales doivent contenir au moins 10 caractères';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                ElevatedButton.icon(
                  onPressed: (_selectedSlot == null) ? null : _submitUpdate,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  icon: const Icon(Icons.edit),
                  label: const Text(
                    'Modifier la réservation',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverbookingAlert() {
    return Padding(
      padding: const EdgeInsets.only(top: 24.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF7E6),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFFFD591)),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_rounded, color: Colors.orange),
                SizedBox(width: 8),
                Text(
                  'Surréservation (capacité)',
                  style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              'La capacité du restaurant pour ce créneau pourrait être insuffisante pour le nombre de convives demandé.',
              style: TextStyle(fontSize: 13, color: Colors.black87, height: 1.3),
            ),
          ],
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