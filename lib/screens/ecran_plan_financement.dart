import 'package:ceg_suivi/core/services/formatters.dart';
import 'package:ceg_suivi/providers/lignes_budget_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Écran du plan de financement avec lignes budgétaires.
class EcranPlanFinancement extends StatelessWidget {
  const EcranPlanFinancement({super.key});

  @override
  Widget build(BuildContext context) {
    final lignes = context.watch<LignesBudgetProvider>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Plan de financement - Lignes budgétaires',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          if (lignes.charge)
            const Center(child: CircularProgressIndicator())
          else ...[
            Row(
              children: [
                Expanded(child: _carte('Total lignes', Formatters.fcfa(lignes.totalLignes), Icons.list)),
                const SizedBox(width: 12),
                Expanded(child: _carte('Source CEG', Formatters.fcfa(lignes.totalCeg), Icons.business)),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: lignes.lignes.length,
                itemBuilder: (context, i) {
                  final l = lignes.lignes[i];
                  return ListTile(
                    title: Text('${l.code} - ${l.libelle}'),
                    subtitle: Text('Source : ${l.sourceFinancement}'),
                    trailing: Text(Formatters.fcfa(l.montant), style: const TextStyle(fontWeight: FontWeight.bold)),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _carte(String titre, String valeur, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: const Color(0xFF1565C0)),
            const SizedBox(height: 12),
            Text(titre, style: const TextStyle(fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 6),
            Text(valeur, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
