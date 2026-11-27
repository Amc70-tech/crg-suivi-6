import 'package:ceg_suivi/core/services/formatters.dart';
import 'package:ceg_suivi/data/models/tranche.dart';
import 'package:ceg_suivi/providers/financement_provider.dart';
import 'package:ceg_suivi/providers/projet_provider.dart';
import 'package:ceg_suivi/providers/tranches_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Tableau de bord avec indicateurs clés.
class EcranTableauBord extends StatelessWidget {
  const EcranTableauBord({super.key});

  @override
  Widget build(BuildContext context) {
    final financement = context.watch<FinancementProvider>();
    final tranches = context.watch<TranchesProvider>();
    final projet = context.watch<ProjetProvider>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tableau de bord',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: _carte('Montant total', Formatters.fcfa(financement.montantTotalFinancement), Icons.attach_money)),
              const SizedBox(width: 12),
              Expanded(child: _carte('CEG utilisé', Formatters.fcfa(financement.cegUtilise), Icons.business_center)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _carte('Tranches prévues', Formatters.fcfa(tranches.totalPrevu), Icons.schedule)),
              const SizedBox(width: 12),
              Expanded(child: _carte('Tranches versées', Formatters.fcfa(tranches.totalVerse), Icons.check_circle)),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Détail des tranches',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              itemCount: tranches.tranches.length,
              itemBuilder: (context, i) {
                final t = tranches.tranches[i];
                Color couleurStatut;
                switch (t.statut) {
                  case StatutTranche.versee:
                    couleurStatut = Colors.green;
                    break;
                  case StatutTranche.enCours:
                    couleurStatut = Colors.orange;
                    break;
                  case StatutTranche.cloturee:
                    couleurStatut = Colors.teal;
                    break;
                  case StatutTranche.annulee:
                    couleurStatut = Colors.red;
                    break;
                  case StatutTranche.prevue:
                  default:
                    couleurStatut = Colors.blue;
                }
                return ListTile(
                  leading: CircleAvatar(child: Text('${t.numero}'), backgroundColor: couleurStatut.withOpacity(0.2)),
                  title: Text('Tranche ${t.numero}'),
                  subtitle: Text(
                    'Prévue : ${Formatters.fcfa(t.montantPrevu)} - Versée : ${Formatters.fcfa(t.montantVerse)}',
                  ),
                  trailing: Chip(
                    label: Text(t.statut.libelle),
                    backgroundColor: couleurStatut.withOpacity(0.15),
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
            Row(
              children: [
                Icon(icon, color: const Color(0xFF1565C0)),
                const Spacer(),
              ],
            ),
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
