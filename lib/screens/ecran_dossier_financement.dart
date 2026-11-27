import 'package:ceg_suivi/core/services/formatters.dart';
import 'package:ceg_suivi/data/models/utilisateur.dart';
import 'package:ceg_suivi/providers/financement_provider.dart';
import 'package:ceg_suivi/providers/projet_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

/// Écran du dossier de financement (convention, accord IFP, plan).
class EcranDossierFinancement extends StatelessWidget {
  const EcranDossierFinancement({super.key});

  @override
  Widget build(BuildContext context) {
    final financement = context.watch<FinancementProvider>();
    final projet = context.watch<ProjetProvider>();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Dossier de financement',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          if (financement.charge)
            const Center(child: CircularProgressIndicator())
          else ...[
            if (financement.convention != null) ...[
              _section('Convention', [
                _ligne('Numéro', financement.convention!.numero),
                _ligne('Apport', Formatters.fcfa(financement.convention!.montantApport)),
                _ligne('Crédit IFP', Formatters.fcfa(financement.convention!.montantCreditIfp)),
                _ligne('CEG', Formatters.fcfa(financement.convention!.montantCeg)),
                _ligne('Total', Formatters.fcfa(financement.convention!.montantTotal)),
                _ligne('Date signature', Formatters.dateCourt(financement.convention!.dateSignature)),
              ]),
              const SizedBox(height: 16),
              if (financement.accordCredit != null) ...[
                _section('Accord de crédit IFP', [
                  _ligne('Numéro', financement.accordCredit!.numero),
                  _ligne('Montant', Formatters.fcfa(financement.accordCredit!.montant)),
                  _ligne('Taux', '${financement.accordCredit!.tauxInteret} %'),
                  _ligne('Durée', '${financement.accordCredit!.dureeMois} mois'),
                  _ligne('Date accord', Formatters.dateCourt(financement.accordCredit!.dateAccord)),
                ]),
                const SizedBox(height: 16),
              ],
              if (financement.planFinancement != null) ...[
                _section('Plan de financement', [
                  _ligne('Référence', financement.planFinancement!.reference),
                  _ligne('Montant total', Formatters.fcfa(financement.planFinancement!.montantTotal)),
                  _ligne('CEG', Formatters.fcfa(financement.planFinancement!.montantCeg)),
                  _ligne('Apport', Formatters.fcfa(financement.planFinancement!.apport)),
                  _ligne('Crédit IFP', Formatters.fcfa(financement.planFinancement!.creditIfp)),
                  _ligne('Approuvé', financement.planFinancement!.estApprouve ? 'Oui' : 'Non'),
                ]),
              ],
            ] else ...[
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Aucun dossier de financement disponible.'),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _section(String titre, List<Widget> lignes) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              titre,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1565C0)),
            ),
          ),
          ...lignes.map((l) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: l,
          )),
          const Divider(height: 1),
        ],
      ),
    );
  }

  Widget _ligne(String label, String valeur) {
    return Row(
      children: [
        SizedBox(width: 120, child: Text(label, style: const TextStyle(color: Colors.grey))),
        Expanded(child: Text(valeur, style: const TextStyle(fontWeight: FontWeight.w500))),
      ],
    );
  }
}
