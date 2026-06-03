import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prbd_2526_g01/models/restaurant.dart';
import 'package:prbd_2526_g01/providers/manager_provider.dart';
import 'package:prbd_2526_g01/views/widgets/simulated_time_banner.dart';

class EditServicePage extends ConsumerStatefulWidget {
  final int? serviceId;
  final int restaurantId;

  const EditServicePage({
    super.key,
    this.serviceId,
    required this.restaurantId,
  });

  @override
  ConsumerState<EditServicePage> createState() => _EditServicePageState();
}

class _EditServicePageState extends ConsumerState<EditServicePage> {
  bool _isLoading = false;
  String? _impactErrorMessage;

  List<int> _availableMinutes = [0, 15, 30, 45];

  String? _selectedDay;
  int? _startHour;
  int? _startMin;
  int? _endHour;
  int? _endMin;

  final List<String> _daysOfWeekFR = [
    'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'
  ];

  @override
  void initState() {
    super.initState();
    _initializeScreen();
  }

  Future<void> _initializeScreen() async {
    setState(() {
      _isLoading = true;
      _impactErrorMessage = null;

      _selectedDay = null;
      _startHour = null;
      _startMin = null;
      _endHour = null;
      _endMin = null;
    });

    try {
      final Restaurant? restaurant = await ref.read(managerStateProvider.notifier).getRestaurantById(widget.restaurantId);
      final int slotDuration = restaurant?.slotDuration ?? 30;
      _generateMinutesSlots(slotDuration);

      if (widget.serviceId != null) {
        final data = await ref.read(managerStateProvider.notifier).getServiceById(widget.serviceId!);

        setState(() {
          int dayIndex = data['day_of_week'] - 1;
          if (dayIndex >= 0 && dayIndex < _daysOfWeekFR.length) {
            _selectedDay = _daysOfWeekFR[dayIndex];
          }

          final String startTime = data['start_time'] ?? "12:00:00";
          final String endTime = data['end_time'] ?? "14:00:00";

          _startHour = int.parse(startTime.split(':')[0]);
          _startMin = int.parse(startTime.split(':')[1]);
          _endHour = int.parse(endTime.split(':')[0]);
          _endMin = int.parse(endTime.split(':')[1]);
        });
      }
    } catch (e) {
      debugPrint('Erreur lors de l\'initialisation de l\'écran : $e');
    } finally {
      setState(() => _isLoading = false);
      if (widget.serviceId != null) {
        _checkServiceImpact();
      }
    }
  }

  void _generateMinutesSlots(int duration) {
    List<int> slots = [];
    for (int m = 0; m < 60; m += duration) {
      slots.add(m);
    }
    setState(() {
      _availableMinutes = slots.isNotEmpty ? slots : [0, 15, 30, 45];
    });
  }

  bool get _isTimeRangeInvalid {
    if (_startHour == null || _startMin == null || _endHour == null || _endMin == null) {
      return false;
    }
    final int startTotalMinutes = (_startHour! * 60) + _startMin!;
    final int endTotalMinutes = (_endHour! * 60) + _endMin!;
    return endTotalMinutes <= startTotalMinutes;
  }

  bool get _isDurationTooShort {
    if (_startHour == null || _startMin == null || _endHour == null || _endMin == null) {
      return false;
    }
    final int startTotalMinutes = (_startHour! * 60) + _startMin!;
    final int endTotalMinutes = (_endHour! * 60) + _endMin!;
    return (endTotalMinutes - startTotalMinutes) < 60;
  }

  Future<void> _checkServiceImpact() async {
    if (widget.serviceId == null) return;
    if (_selectedDay == null || _startHour == null || _startMin == null || _endHour == null || _endMin == null) return;
    if (_isTimeRangeInvalid || _isDurationTooShort) return;

    final int dayId = _daysOfWeekFR.indexOf(_selectedDay!) + 1;
    final String startTime = '${_startHour!.toString().padLeft(2, '0')}:${_startMin!.toString().padLeft(2, '0')}:00';
    final String endTime = '${_endHour!.toString().padLeft(2, '0')}:${_endMin!.toString().padLeft(2, '0')}:00';

    try {
      final result = await ref.read(managerStateProvider.notifier).updateService(
        serviceId: widget.serviceId!,
        restaurantId: widget.restaurantId,
        newDay: dayId,
        newStart: startTime,
        newEnd: endTime,
        force: false,
      );

      final bool isUpdated = result['is_updated'] ?? false;
      final int count = result['impacted_reservations_count'] ?? 0;

      setState(() {
        if (!isUpdated && count > 0) {
          _impactErrorMessage = 'Modification impossible : $count réservation(s) confirmée(s) ou en attente serait en dehors des horaires du service.';
        } else {
          _impactErrorMessage = null;
        }
      });
    } catch (e) {
      debugPrint('Erreur lors de la vérification d\'impact : $e');
      setState(() {
        _impactErrorMessage = "Erreur technique : Impossible de vérifier l'impact sur les réservations.";
      });
    }
  }

  Future<void> _handleSave() async {
    final int dayId = _daysOfWeekFR.indexOf(_selectedDay!) + 1;
    final String startTime = '${_startHour!.toString().padLeft(2, '0')}:${_startMin!.toString().padLeft(2, '0')}:00';
    final String endTime = '${_endHour!.toString().padLeft(2, '0')}:${_endMin!.toString().padLeft(2, '0')}:00';

    setState(() => _isLoading = true);

    try {
      await ref.read(managerStateProvider.notifier).updateService(
        serviceId: widget.serviceId,
        restaurantId: widget.restaurantId,
        newDay: dayId,
        newStart: startTime,
        newEnd: endTime,
        force: true,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(widget.serviceId == null ? 'Service créé avec succès !' : 'Service mis à jour avec succès'),
              backgroundColor: Colors.green
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) {
        String cleanMessage = e.toString().replaceAll('Exception: ', '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(cleanMessage), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Logic pour les erreurs de cohérence globale des heures (seulement si tout est rempli)
  String? _getLocalValidationErrorMessage() {
    if (_isTimeRangeInvalid) {
      return "L'heure de fin doit être après l'heure de début";
    }
    if (_isDurationTooShort) {
      return "La durée du service doit être d'au moins 1 heure";
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final bool isFormValid = _selectedDay != null && _startHour != null && _startMin != null && _endHour != null && _endMin != null;
    final String? localErrorMessage = _getLocalValidationErrorMessage();
    final bool isSaveDisabled = _isLoading || !isFormValid || localErrorMessage != null || _impactErrorMessage != null;

    // Détection des oublis de sélection par bloc
    final bool showStartValidationError = _selectedDay != null && (_startHour == null || _startMin == null);
    final bool showEndValidationError = _selectedDay != null && (_endHour == null || _endMin == null);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(widget.serviceId == null ? 'Nouveau service' : 'Modifier le service'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Enregistrer',
            onPressed: isSaveDisabled ? null : _handleSave,
            icon: const Icon(Icons.save),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Rafraîchir les données',
            onPressed: _initializeScreen,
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
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. SELECTEUR DU JOUR
              DropdownButtonFormField<String>(
                value: _selectedDay,
                hint: const Text('Jour'),
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: _daysOfWeekFR.map((day) => DropdownMenuItem(value: day, child: Text(day))).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedDay = val);
                    _checkServiceImpact();
                  }
                },
              ),

              // Erreur d'impact API (Juste sous le jour, cf. image_12257f.png)
              if (_impactErrorMessage != null) ...[
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.error_outline, color: Color(0xFFFF4D4F), size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _impactErrorMessage!,
                        style: const TextStyle(color: Color(0xFFFF4D4F), fontSize: 13, height: 1.3),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),

              // 2. BLOC HEURE DE DÉBUT
              _buildTimeRow(
                labelHour: 'Heure de début (heure)',
                labelMin: 'Minutes',
                currentHour: _startHour,
                currentMin: _startMin,
                onHourChanged: (val) {
                  setState(() => _startHour = val);
                  _checkServiceImpact();
                },
                onMinChanged: (val) {
                  setState(() => _startMin = val);
                  _checkServiceImpact();
                },
              ),
              // 💡 REINTEGRATION : Message d'erreur s'il manque l'heure de début
              if (showStartValidationError)
                const Padding(
                  padding: EdgeInsets.only(top: 8.0, left: 4.0),
                  child: Text('Sélectionnez une heure de début', style: TextStyle(color: Colors.red, fontSize: 12)),
                ),
              const SizedBox(height: 16),

              // 3. BLOC HEURE DE FIN
              _buildTimeRow(
                labelHour: 'Heure de fin (heure)',
                labelMin: 'Minutes',
                currentHour: _endHour,
                currentMin: _endMin,
                onHourChanged: (val) {
                  setState(() => _endHour = val);
                  _checkServiceImpact();
                },
                onMinChanged: (val) {
                  setState(() => _endMin = val);
                  _checkServiceImpact();
                },
              ),
              // 💡 REINTEGRATION : Message d'erreur s'il manque l'heure de fin
              if (showEndValidationError)
                const Padding(
                  padding: EdgeInsets.only(top: 8.0, left: 4.0),
                  child: Text('Sélectionnez une heure de fin', style: TextStyle(color: Colors.red, fontSize: 12)),
                ),

              // 4. ERREURS DE COHÉRENCE GLOBALES (Inversion de temps, ou durée < 1h)
              if (localErrorMessage != null) ...[
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.error_outline, color: Color(0xFFFF4D4F), size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        localErrorMessage,
                        style: const TextStyle(color: Color(0xFFFF4D4F), fontSize: 13, height: 1.3),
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
  }

  Widget _buildTimeRow({
    required String labelHour,
    required String labelMin,
    required int? currentHour,
    required int? currentMin,
    required ValueChanged<int> onHourChanged,
    required ValueChanged<int> onMinChanged,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: DropdownButtonFormField<int>(
            value: currentHour,
            hint: const Text('--'),
            decoration: InputDecoration(labelText: labelHour, border: const OutlineInputBorder()),
            items: [
              for (int h = 0; h < 24; h++)
                DropdownMenuItem<int>(value: h, child: Text('${h.toString().padLeft(2, '0')} h')),
            ],
            onChanged: (val) { if (val != null) onHourChanged(val); },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DropdownButtonFormField<int>(
            value: currentMin,
            hint: const Text('--'),
            decoration: InputDecoration(labelText: labelMin, border: const OutlineInputBorder()),
            items: _availableMinutes
                .map((m) => DropdownMenuItem<int>(value: m, child: Text('${m.toString().padLeft(2, '0')} min')))
                .toList(),
            onChanged: (val) { if (val != null) onMinChanged(val); },
          ),
        ),
      ],
    );
  }
}