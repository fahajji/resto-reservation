import 'package:flutter/material.dart';
import 'package:prbd_2526_g01/providers/reservation_provider.dart';

class DebugPanel extends StatelessWidget {
  final Function loginAction;
  final List<String> users;

  DebugPanel({required this.loginAction, required this.users});

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              'Raccourcis de débogage',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            const Text(
              'Se connecter directement en tant que :',
              style: TextStyle(fontSize: 13, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => loginAction(context, 'brlacroix@epfc.eu', password : 'Password1,'),
                    icon: const Icon(Icons.person),
                    label: const Text('Client (Bruno)'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => loginAction(context, 'mamichel@epfc.eu',  password : 'Password1,'),
                    icon: const Icon(Icons.person),
                    label: const Text('Client (Marc)'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => loginAction(context, 'bepenelle@epfc.eu', password : 'Password1,'),
                    icon: const Icon(Icons.manage_accounts),
                    label: const Text('Manager (Benoît)'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => loginAction(context, 'gedielman@epfc.eu', password : 'Password1,'),
                    icon: const Icon(Icons.manage_accounts),
                    label: const Text('Manager (Geoffrey)'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () async {
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Réinitialiser la base de données'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
