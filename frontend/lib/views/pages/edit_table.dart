import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prbd_2526_g01/core/services/table_api.dart';
import 'package:prbd_2526_g01/providers/manager_provider.dart';
import 'package:prbd_2526_g01/views/widgets/simulated_time_banner.dart';

class EditTablePage extends ConsumerStatefulWidget {
  final int? tableId;
  final int restaurantId;

  const EditTablePage({
    super.key,
    required this.tableId,
    required this.restaurantId,
  });

  @override
  ConsumerState<EditTablePage> createState() => _EditTablePageState();
}

class _EditTablePageState extends ConsumerState<EditTablePage> {
  final _formKey = GlobalKey<FormState>();
  final _numberController = TextEditingController();

  int _capacity = 2;
  int _minCapacityAllowed = 1;
  bool _isLoading = true;

  String? _numberFieldError;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _numberController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    if (widget.tableId == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final table = await TableApi.getAndCheckTableImpact(
        tableId: widget.tableId!,
        inputNumber: 0,
        restaurantId: widget.restaurantId,
      );

      setState(() {
        _numberController.text = table.tableNumber.toString();
        _capacity = table.capacity;
        _minCapacityAllowed = table.minRequiredCapacity ?? 1;
      });
    } catch (e, st) {
      debugPrint('Erreur chargement initial : $e\n$st');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _checkLiveImpact() async {
    final inputNum = int.tryParse(_numberController.text) ?? 0;
    if (inputNum == 0) {
      setState(() => _numberFieldError = null);
      return;
    }

    try {
      final table = await TableApi.getAndCheckTableImpact(
        tableId: widget.tableId ?? 0,
        inputNumber: inputNum,
        restaurantId: widget.restaurantId,
      );

      setState(() {
        _numberFieldError = table.isNumberDuplicate == true
            ? 'Ce numéro de table est déjà utilisé pour ce restaurant.'
            : null;

        if (widget.tableId != null) {
          _minCapacityAllowed = table.minRequiredCapacity ?? 1;
        }
      });
    } catch (e, st) {
      debugPrint('Erreur live impact : $e\n$st');
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate() || _numberFieldError != null) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final int finalNumber = int.parse(_numberController.text);

      await ref.read(managerStateProvider.notifier).saveTable(
        tableId: widget.tableId,
        restaurantId: widget.restaurantId,
        newNumber: finalNumber,
        newCapacity: _capacity,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.tableId == null ? 'Table créée avec succès' : 'Table mise à jour avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e, st) {
      final errorString = e.toString();
      debugPrint('Erreur lors de la sauvegarde de la table : $e\n$st');

      if (errorString.contains('DUPLICATE_NUMBER') ||
          errorString.contains('23505') ||
          errorString.contains('enregistrement de la table')) {
        setState(() {
          _numberFieldError = 'Ce numéro de table est déjà utilisé pour ce restaurant.';
        });
      } else {
        if (mounted) {
          String cleanMessage = errorString.replaceAll('Exception: ', '');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur : $cleanMessage'), backgroundColor: Colors.red),
          );
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isSaveDisabled = _isLoading || _numberFieldError != null;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(widget.tableId == null ? 'Nouvelle table' : 'Modifier la table'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Enregistrer',
            onPressed: isSaveDisabled ? null : _handleSave,
            icon: const Icon(Icons.save),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Réinitialiser',
            onPressed: () {
              setState(() {
                _isLoading = true;
                _numberFieldError = null;
                if (widget.tableId == null) {
                  _numberController.clear();
                  _capacity = 2;
                  _isLoading = false;
                } else {
                  _loadInitialData();
                }
              });
            },
          ),
        ],
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        elevation: 2,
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
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                TextFormField(
                  controller: _numberController,
                  decoration: InputDecoration(
                    labelText: 'Numéro de table',
                    border: const OutlineInputBorder(),
                    errorText: _numberFieldError,
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    _checkLiveImpact();
                  },
                  validator: (val) => (val == null || val.trim().isEmpty) ? 'Le numéro est requis' : null,
                ),
                const SizedBox(height: 24),

                const Text(
                  'Capacité',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 8),

                Row(
                  children: [
                    Tooltip(
                      message: _capacity == _minCapacityAllowed && _minCapacityAllowed > 1
                          ? 'Impossible de diminuer la capacité : une ou plusieurs réservations utilisent cette table et nécessitent au moins cette capacité.'
                          : (_capacity <= 1 ? 'Capacité minimale (1 personne)' : ''),
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      showDuration: const Duration(seconds: 4),
                      triggerMode: TooltipTriggerMode.tap,
                      child: IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: (_capacity <= _minCapacityAllowed)
                            ? null
                            : () {
                          setState(() => _capacity--);
                          _checkLiveImpact();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$_capacity ${_capacity > 1 ? 'personnes' : 'personne'}',
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.add),
                      onPressed: () {
                        setState(() => _capacity++);
                        _checkLiveImpact();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}