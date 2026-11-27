import 'package:ceg_suivi/core/services/formatters.dart';
import 'package:ceg_suivi/data/models/utilisateur.dart';
import 'package:ceg_suivi/providers/auth_provider.dart';
import 'package:ceg_suivi/providers/projet_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Écran d'accueil avec résumé du projet actif.
class EcranAccueil extends StatefulWidget {
  const EcranAccueil({super.key});

  @override
  State<EcranAccueil> createState() => _EcranAccueilState();
}

class _EcranAccueilState extends State<EcranAccueil> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pp = context.read<ProjetProvider>();
      pp.chargerProjets().then((_) {
        if (pp.projets.isNotEmpty) {
          pp.setProjetActif(pp.projets.first);
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final projet = context.watch<ProjetProvider>();
    final p = projet.projetActif;

    return RefreshIndicator(
      onRefresh: () async {
        final pp = context.read<ProjetProvider>();
        await pp.chargerProjets();
        if (pp.projets.isNotEmpty) pp.setProjetActif(pp.projets.first);
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // En-tête utilisateur
          Card(
            color: const Color(0xFF1565C0),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.white.withOpacity(0.2),
                    child: const Icon(Icons.person, color: Colors.white, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bienvenue, ${auth.utilisateur?.nomComplet ?? 'Utilisateur'}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Rôle : ${auth.utilisateur?.role.libelle ?? '-'}',
                          style: TextStyle(color: Colors.white.withOpacity(0.9)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Projet actif
          const Text('Projet actif',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (p != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.folder, color: Color(0xFF1565C0)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            p.nom,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                        Chip(
                          label: Text(p.statut.libelle,
                              style: const TextStyle(
                                  fontSize: 11, color: Colors.white)),
                          backgroundColor: _couleurStatut(p.statut),
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    _ligne('Référence', p.reference),
                    _ligne('Montant demandé', Formatters.fcfa(p.montantDemande)),
                    _ligne('Apport propre', Formatters.fcfa(p.apport)),
                    _ligne('Crédit bancaire', Formatters.fcfa(p.montantCreditBancaire)),
                    _ligne('Subvention CEG', Formatters.fcfa(p.montantCeg)),
                    _ligne('Fenêtre', p.fenetre.libelle),
                    _ligne('Région', p.region.libelle),
                    _ligne('Filière', p.filiere.libelle),
                  ],
                ),
              ),
            )
          else
            const Card(
              child: ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Aucun projet actif.'),
                subtitle: Text('Créez un projet dans le dossier de financement.'),
              ),
            ),
          const SizedBox(height: 16),

          // Raccourcis
          const Text('Accès rapide',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          _raccourci(context, Icons.folder, 'Dossier de financement',
              '/dossier_financement', const Color(0xFF1565C0)),
          _raccourci(context, Icons.account_balance_wallet, 'Plan de financement',
              '/plan_financement', const Color(0xFF1F6F43)),
          _raccourci(context, Icons.attach_money, 'Tranches',
              '/tranches', const Color(0xFFF5A623)),
          _raccourci(context, Icons.receipt, 'Dépenses',
              '/depenses', const Color(0xFF2E86AB)),
          _raccourci(context, Icons.dashboard, 'Tableau de bord',
              '/tableau_bord', const Color(0xFF1565C0)),
          if (auth.estAdmin)
            _raccourci(context, Icons.manage_accounts, 'Utilisateurs',
                '/utilisateurs', const Color(0xFFC0392B)),
          _raccourci(context, Icons.notifications, 'Alertes',
              '/alertes', const Color(0xFFE67E22)),
        ],
      ),
    );
  }

  Widget _ligne(String label, String valeur) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label,
                style: const TextStyle(color: Color(0xFF5A5A5A), fontSize: 13)),
          ),
          Expanded(
            child: Text(valeur,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  Widget _raccourci(
      BuildContext context, IconData icon, String titre, String route, Color couleur) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: couleur.withOpacity(0.15),
          child: Icon(icon, color: couleur),
        ),
        title: Text(titre),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.pushNamed(context, route),
      ),
    );
  }

  Color _couleurStatut(StatutProjet s) {
    switch (s) {
      case StatutProjet.brouillon:
        return const Color(0xFF9E9E9E);
      case StatutProjet.soumis:
        return const Color(0xFFF5A623);
      case StatutProjet.instruit:
        return const Color(0xFF2E86AB);
      case StatutProjet.accorde:
        return const Color(0xFF27AE60);
      case StatutProjet.rejete:
        return const Color(0xFFC0392B);
      case StatutProjet.cloture:
        return const Color(0xFF1565C0);
      case StatutProjet.archive:
        return const Color(0xFF546E7A);
    }
  }
}