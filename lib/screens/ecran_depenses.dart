import 'package:ceg_suivi/core/services/formatters.dart';
import 'package:ceg_suivi/data/models/depense.dart';
import 'package:ceg_suivi/data/models/plan_financement.dart';
import 'package:ceg_suivi/providers/depense_provider.dart';
import 'package:ceg_suivi/providers/financement_provider.dart';
import 'package:ceg_suivi/providers/projet_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Écran de saisie et de suivi des dépenses réelles.
class EcranDepenses extends StatefulWidget {
  const EcranDepenses({super.key});

  @override
  State<EcranDepenses> createState() => _EcranDepensesState();
}

class _EcranDepensesState extends State<EcranDepenses> {
  final _formKey = GlobalKey<FormState>();
  final _libelleCtrl = TextEditingController();
  final _montantCtrl = TextEditingController();
  final _fournisseurCtrl = TextEditingController();
  final _factureCtrl = TextEditingController();
  int? _ligneIdSelectionnee;
  String _source = 'CEG';
  DateTime _date = DateTime.now();
  bool _edition = false;
  int? _depenseIdEditee;
  bool _afficherForm = false;

  static const _sources = ['CEG', 'APPORT', 'CREDIT_IFP', 'AUTRE'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<ProjetProvider>().projetActif;
      if (p != null && p.id != null) {
        context.read<DepenseProvider>().lierProjet(p.id!);
      }
    });
  }

  @override
  void dispose() {
    _libelleCtrl.dispose();
    _montantCtrl.dispose();
    _fournisseurCtrl.dispose();
    _factureCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dep = context.watch<DepenseProvider>();
    final lignes = context.watch<FinancementProvider>().lignes;

    return Scaffold(
      body: dep.charge
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add),
                    label: const Text('Nouvelle dépense'),
                    onPressed: () => setState(() => _afficherForm = true),
                  ),
                  if (_afficherForm) ...[
                    const SizedBox(height: 12),
                    _formulaire(lignes),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    'Dépenses saisies (${dep.depenses.length})',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (dep.depenses.isEmpty)
                    const Card(
                      child: ListTile(
                        leading: Icon(Icons.receipt_long_outlined),
                        title: Text('Aucune dépense saisie.'),
                      ),
                    )
                  else
                    Column(
                      children:
                          dep.depenses.map((d) => _carteDepense(d, lignes)).toList(),
                    ),
                  const SizedBox(height: 12),
                  Card(
                    child: ListTile(
                      title: const Text('Total dépenses',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      trailing: Text(Formatters.fcfa(dep.totalDepenses),
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _formulaire(List<LigneBudget> lignes) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _edition ? 'Modifier la dépense' : 'Nouvelle dépense',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'Ligne budgétaire'),
                value: _ligneIdSelectionnee,
                items: lignes.map((l) {
                  return DropdownMenuItem<int>(
                    value: l.id,
                    child: Text('${l.code} — ${l.libelle}'),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _ligneIdSelectionnee = v),
                validator: (v) => v == null ? 'Ligne requise' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _libelleCtrl,
                decoration: const InputDecoration(labelText: 'Libellé de la dépense'),
                validator: (v) => (v == null || v.isEmpty) ? 'Libellé requis' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _montantCtrl,
                decoration: const InputDecoration(labelText: 'Montant (FCFA)'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Montant requis';
                  if (double.tryParse(v) == null) return 'Montant invalide';
                  return null;
                },
              ),
              const SizedBox(height: 10),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Date : ${Formatters.dateCourt(_date)}'),
                trailing: IconButton(
                  icon: const Icon(Icons.calendar_today),
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2030),
                    );
                    if (d != null) setState(() => _date = d);
                  },
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _fournisseurCtrl,
                decoration:
                    const InputDecoration(labelText: 'Fournisseur (optionnel)'),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _factureCtrl,
                decoration:
                    const InputDecoration(labelText: 'N° facture (optionnel)'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                decoration:
                    const InputDecoration(labelText: 'Source de financement'),
                value: _source,
                items: _sources.map((s) {
                  return DropdownMenuItem(value: s, child: Text(s));
                }).toList(),
                onChanged: (v) => setState(() => _source = v!),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      icon: Icon(_edition ? Icons.save : Icons.check),
                      label: Text(_edition ? 'Enregistrer' : 'Valider la dépense'),
                      onPressed: _sauverDepense,
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: _annulerForm,
                    child: const Text('Annuler'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _sauverDepense() async {
    if (!_formKey.currentState!.validate()) return;
    final p = context.read<ProjetProvider>().projetActif;
    if (p == null || p.id == null) return;
    final dep = context.read<DepenseProvider>();
    final montant = double.parse(_montantCtrl.text);

    if (_edition && _depenseIdEditee != null) {
      final ancienne = dep.depenses.firstWhere((d) => d.id == _depenseIdEditee);
      final modifiee = Depense(
        id: ancienne.id,
        projetId: p.id!, 
        ligneBudgetId: _ligneIdSelectionnee,
        libelle: _libelleCtrl.text,
        montant: montant,
        sourceFinancement: _source,
        statut: ancienne.statut,
        dateDepense: _date,
        justificatifPath: ancienne.justificatifPath,
        numeroFacture: _factureCtrl.text.isEmpty ? null : _factureCtrl.text,
        fournisseur:
            _fournisseurCtrl.text.isEmpty ? null : _fournisseurCtrl.text,
        dateCreation: ancienne.dateCreation,
      );
      final ok = await dep.modifierDepense(modifiee);
      if (ok) {
        _annulerForm();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Dépense modifiée.')),
          );
        }
      }
    } else {
      final depense = Depense(
        projetId: p.id!, 
        ligneBudgetId: _ligneIdSelectionnee,
        libelle: _libelleCtrl.text,
        montant: montant,
        sourceFinancement: _source,
        statut: StatutDepense.saisie,
        dateDepense: _date,
        numeroFacture: _factureCtrl.text.isEmpty ? null : _factureCtrl.text,
        fournisseur:
            _fournisseurCtrl.text.isEmpty ? null : _fournisseurCtrl.text,
        dateCreation: DateTime.now(),
      );
      final id = await dep.ajouterDepense(depense);
      if (id != null) {
        _annulerForm();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Dépense enregistrée.')),
          );
        }
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(dep.messageErreur ?? 'Erreur'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _annulerForm() {
    setState(() {
      _afficherForm = false;
      _edition = false;
      _depenseIdEditee = null;
      _libelleCtrl.clear();
      _montantCtrl.clear();
      _fournisseurCtrl.clear();
      _factureCtrl.clear();
      _ligneIdSelectionnee = null;
      _source = 'CEG';
      _date = DateTime.now();
    });
  }

  Widget _carteDepense(Depense d, List<LigneBudget> lignes) {
    final ligne = lignes.where((l) => l.id == d.ligneBudgetId).firstOrNull;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _couleurSource(d.sourceFinancement).withOpacity(0.15),
          child: Icon(Icons.receipt_long,
              color: _couleurSource(d.sourceFinancement), size: 20),
        ),
        title: Text(d.libelle,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        subtitle: Text(
          '${Formatters.dateCourt(d.dateDepense)} • ${ligne?.libelle ?? '—'} • ${d.sourceFinancement}'
          '${d.fournisseur != null ? ' • ${d.fournisseur}' : ''}',
          style: const TextStyle(fontSize: 11, color: Color(0xFF5A5A5A)),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(Formatters.fcfa(d.montant),
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'edit') {
                  setState(() {
                    _edition = true;
                    _afficherForm = true;
                    _depenseIdEditee = d.id;
                    _libelleCtrl.text = d.libelle;
                    _montantCtrl.text = d.montant.toStringAsFixed(0);
                    _fournisseurCtrl.text = d.fournisseur ?? '';
                    _factureCtrl.text = d.numeroFacture ?? '';
                    _ligneIdSelectionnee = d.ligneBudgetId;
                    _source = d.sourceFinancement;
                    _date = d.dateDepense;
                  });
                } else if (v == 'delete') {
                  final ok =
                      await context.read<DepenseProvider>().supprimerDepense(d.id!);
                  if (ok && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Dépense supprimée.')),
                    );
                  }
                } else if (v == 'justificatif') {
                  _attacherJustificatif(d);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'edit', child: Text('Modifier')),
                PopupMenuItem(
                    value: 'justificatif', child: Text('Attacher un justificatif')),
                PopupMenuItem(value: 'delete', child: Text('Supprimer')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _couleurSource(String s) {
    switch (s) {
      case 'CEG':
        return const Color(0xFF1F6F43);
      case 'APPORT':
        return const Color(0xFFF5A623);
      case 'CREDIT_IFP':
        return const Color(0xFF2E86AB);
      default:
        return const Color(0xFF757575);
    }
  }

  Future<void> _attacherJustificatif(Depense d) async {
    final nomCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Attacher un justificatif'),
        content: TextField(
          controller: nomCtrl,
          decoration: const InputDecoration(
            labelText: 'Chemin du fichier (simulation)',
            hintText: 'documents/facture.pdf',
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Attacher')),
        ],
      ),
    );
    if (ok != true || nomCtrl.text.isEmpty) return;
    final success = await context
        .read<DepenseProvider>()
        .attacherJustificatif(d.id!, nomCtrl.text);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Justificatif "${nomCtrl.text}" attaché.')),
      );
    }
  }
}