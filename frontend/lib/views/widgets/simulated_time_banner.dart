import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:prbd_2526_g01/providers/simulated_time_provider.dart';

class SimulatedTimeBanner extends ConsumerWidget {
  const SimulatedTimeBanner({super.key});

  void _showSimulatedTimeDialog(BuildContext context, WidgetRef ref, DateTime currentSimulatedTime) {
    DateTime tempTime = currentSimulatedTime;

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
              onPressed: () async {
                await ref.read(simulatedTimeProvider.notifier).changeTime(null);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Effacer (null)'),
            ),
            ElevatedButton(
              onPressed: () async {
                await ref.read(simulatedTimeProvider.notifier).changeTime(tempTime);
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Valider'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final simulatedTime = ref.watch(referenceTimeProvider);

    return InkWell(
      onTap: () => _showSimulatedTimeDialog(context, ref, simulatedTime),
      borderRadius: BorderRadius.circular(4),
      child: Tooltip(
        message: 'Date/heure simulée utilisée pour les tests.\nCliquez pour modifier.',
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
          child: Text(
            DateFormat('EEEE dd/MM/yyyy HH:mm', 'fr_FR').format(simulatedTime),
            style: TextStyle(fontSize: 10, color: Colors.grey[400]),
          ),
        ),
      ),
    );
  }
}