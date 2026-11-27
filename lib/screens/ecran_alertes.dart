import 'package:flutter/material.dart';
import 'package:ceg_suivi/core/services/formatters.dart';
import 'package:ceg_suivi/providers/alertes_provider.dart';
import 'package:provider/provider.dart';

/// Écran des alertes de contrôle.
class EcranAlertes extends StatelessWidget {
  const EcranAlertes({super.key});

  @override
  Widget build(BuildContext context) {
    final alertes = context.watch<AlertesProvider>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Alertes',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Chip(
                label: Text('${alertes.nbNonLues} non lues'),
                backgroundColor: alertes.nbNonLues > 0 ? Colors.orange : Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (alertes.charge)
            const Center(child: CircularProgressIndicator())
          else if (alertes.alertes.isEmpty)
            const Center(child: Text('Aucune alerte.'))
          else
            Expanded(
              child: ListView.builder(
                itemCount: alertes.alertes.length,
                itemBuilder: (context, i) {
                  final a = alertes.alertes[i];
                  Color couleur;
                  switch (a.niveau) {
                    case 'error':
                      couleur = Colors.red;
                      break;
                    case 'warning':
                      couleur = Colors.orange;
                      break;
                    default:
                      couleur = Colors.blue;
                  }
                  return Card(
                    child: ListTile(
                      leading: Icon(Icons.error_outline, color: couleur),
                      title: Text(a.message),
                      subtitle: Text(
                        'Règle : ${a.regleCle} - ${Formatters.dateCourt(a.dateCreation)}',
                      ),
                      trailing: a.lue
                          ? const Icon(Icons.check, color: Colors.green)
                          : const Icon(Icons.mark_email_unread),
                      onTap: () {
                        context.read<AlertesProvider>().marquerLue(a.id!);
                      },
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
