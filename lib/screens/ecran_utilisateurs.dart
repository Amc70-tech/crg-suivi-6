import 'package:ceg_suivi/data/models/utilisateur.dart';
import 'package:ceg_suivi/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Écran de gestion des utilisateurs (réservé à l'Admin).
class EcranUtilisateurs extends StatefulWidget {
  const EcranUtilisateurs({super.key});

  @override
  State<EcranUtilisateurs> createState() => _EcranUtilisateursState();
}

class _EcranUtilisateursState extends State<EcranUtilisateurs> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().chargerUtilisateurs();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final liste = auth.utilisateurs;

    return Scaffold(
      appBar: AppBar(title: const Text('Utilisateurs')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _formulaire(context, null),
        icon: const Icon(Icons.person_add),
        label: const Text('Nouvel utilisateur'),
      ),
      body: auth.charge
          ? const Center(child: CircularProgressIndicator())
          : liste.isEmpty
              ? const Center(child: Text('Aucun utilisateur.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: liste.length,
                  itemBuilder: (context, i) {
                    final u = liste[i];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _couleurRole(u.role),
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                        title: Text('${u.prenom} ${u.nom}'),
                        subtitle: Text('${u.email} • ${u.role.libelle}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _formulaire(context, u),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _supprimer(context, u),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Color _couleurRole(RoleUtilisateur r) {
    switch (r) {
      case RoleUtilisateur.administrateur:
        return const Color(0xFFC0392B);
      case RoleUtilisateur.agent_ceg:
        return const Color(0xFF1F6F43);
      case RoleUtilisateur.agent_ifp:
        return const Color(0xFF2E86AB);
      default:
        return const Color(0xFF757575);
    }
  }

  Future<void> _formulaire(BuildContext context, Utilisateur? u) async {
    final emailCtrl = TextEditingController(text: u?.email ?? '');
    final nomCtrl = TextEditingController(text: u?.nom ?? '');
    final prenomCtrl = TextEditingController(text: u?.prenom ?? '');
    final telCtrl = TextEditingController(text: u?.telephone ?? '');
    final mdpCtrl = TextEditingController();
    var role = u?.role ?? RoleUtilisateur.beneficiaire;
    var region = u?.region ?? Region.niamey;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(u == null ? 'Nouvel utilisateur' : 'Modifier utilisateur'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: prenomCtrl,
                  decoration: const InputDecoration(labelText: 'Prénom'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: nomCtrl,
                  decoration: const InputDecoration(labelText: 'Nom'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: telCtrl,
                  decoration: const InputDecoration(labelText: 'Téléphone'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: mdpCtrl,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: u == null ? 'Mot de passe' : 'Nouveau mot de passe (laisser vide)',
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<RoleUtilisateur>(
                  decoration: const InputDecoration(labelText: 'Rôle'),
                  value: role,
                  items: RoleUtilisateur.values
                      .map((r) => DropdownMenuItem(value: r, child: Text(r.libelle)))
                      .toList(),
                  onChanged: (v) => setState(() => role = v!),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<Region>(
                  decoration: const InputDecoration(labelText: 'Région'),
                  value: region,
                  items: Region.values
                      .map((r) => DropdownMenuItem(value: r, child: Text(r.libelle)))
                      .toList(),
                  onChanged: (v) => setState(() => region = v!),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );

    if (ok != true) return;
    final auth = context.read<AuthProvider>();
    bool success;
    if (u == null) {
      success = await auth.creerUtilisateur(
        email: emailCtrl.text.trim(),
        motDePasse: mdpCtrl.text,
        nom: nomCtrl.text.trim(),
        prenom: prenomCtrl.text.trim(),
        role: role,
        region: region,
        telephone: telCtrl.text.trim().isEmpty ? null : telCtrl.text.trim(),
      );
    } else {
      final modifie = Utilisateur(
        id: u.id,
        email: emailCtrl.text.trim(),
        motDePasseHash: u.motDePasseHash,
        nom: nomCtrl.text.trim(),
        prenom: prenomCtrl.text.trim(),
        role: role,
        region: region,
        telephone: telCtrl.text.trim().isEmpty ? null : telCtrl.text.trim(),
        actif: u.actif,
        dateCreation: u.dateCreation,
      );
      success = await auth.modifierUtilisateur(modifie, motDePasse: mdpCtrl.text);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Utilisateur enregistré.' : (auth.messageErreur ?? 'Erreur')),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  Future<void> _supprimer(BuildContext context, Utilisateur u) async {
    final confirmer = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer cet utilisateur ?'),
        content: Text('${u.prenom} ${u.nom} (${u.email})'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmer != true) return;
    final ok = await context.read<AuthProvider>().supprimerUtilisateur(u.id!);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? 'Utilisateur supprimé.' : 'Erreur suppression.'),
          backgroundColor: ok ? Colors.green : Colors.red,
        ),
      );
    }
  }
}