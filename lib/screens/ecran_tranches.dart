import 'package:ceg_suivi/core/services/formatters.dart';
import 'package:ceg_suivi/data/models/tranche.dart';
import 'package:ceg_suivi/providers/tranches_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Écran des tranches et décaissements.
class EcranTranches extends StatelessWidget {
  const EcranTranches({super.key});

  @override
  Widget build(BuildContext context) {
    final tranches = context.watch<TranchesProvider>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tranches et décaissements',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: _carte('Total prévu', Formatters.fcfa(tranches.totalPrevu), Icons.schedule)),
              const SizedBox(width: 12),
              Expanded(child: _carte('Total versé', Formatters.fcfa(tranches.totalVerse), Icons.check_circle)),
              const SizedBox(width: 12),
              Expanded(child: _carte('Reste à verser', Formatters.fcfa(tranches.resteAVerser), Icons.pending)),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: tranches.tranches.length,
              itemBuilder: (context, i) {
                final t = tranches.tranches[i];
                return Card(
                  child: ListTile(
                    title: Text('Tranche ${t.numero}'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Prévue : ${Formatters.fcfa(t.montantPrevu)}'),
                        Text('Versée : ${Formatters.fcfa(t.montantVerse)}'),
                        Text('Statut : ${t.statut.libelle}'),
                        if (t.datePrevue != null) Text('Date prévue : ${Formatters.dateCourt(t.datePrevue)}'),
                        if (t.dateReelle != null) Text('Date réelle : ${Formatters.dateCourt(t.dateReelle)}'),
                      ],
                    ),
                    trailing: Text('${(t.completitude * 100).toInt()}%', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                );
              },
            ),
          ),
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
