import 'package:ceg_suivi/core/database.dart';
import 'package:ceg_suivi/data/models/depense.dart';
import 'package:flutter/foundation.dart';

/// Gestion des dépenses d'un projet.
class DepenseProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper();
  int? _projetId;
  List<Depense> _depenses = [];
  bool _charge = false;
  String? _messageErreur;

  DepenseProvider({required int projetId}) : _projetId = projetId;

  List<Depense> get depenses => _depenses;
  bool get charge => _charge;
  String? get messageErreur => _messageErreur;

  double get totalDepenses => _depenses.fold(0, (s, d) => s + d.montant);

  double get totalCeg => _depenses
      .where((d) => d.sourceFinancement == 'CEG')
      .fold(0, (s, d) => s + d.montant);

  void lierProjet(int id) {
    _projetId = id;
    chargerDepenses();
  }

  Future<void> chargerDepenses() async {
    if (_projetId == null) return;
    _charge = true;
    notifyListeners();
    try {
      final db = await DatabaseHelper.instance;
      final liste = await db.query(
        'depenses',
        where: 'projet_id = ?',
        whereArgs: [_projetId],
        orderBy: 'date_depense DESC',
      );
      _depenses = liste.map((m) => Depense.fromMap(m)).toList();
    } catch (e) {
      _messageErreur = 'Erreur chargement dépenses : $e';
    } finally {
      _charge = false;
      notifyListeners();
    }
  }

  Future<int?> ajouterDepense(Depense depense) async {
    try {
      final db = await DatabaseHelper.instance;
      final id = await db.insert('depenses', depense.toMap());
      await chargerDepenses();
      return id;
    } catch (e) {
      _messageErreur = 'Erreur ajout dépense : $e';
      return null;
    }
  }

  Future<bool> modifierDepense(Depense depense) async {
    try {
      final db = await DatabaseHelper.instance;
      await db.update(
        'depenses',
        depense.toMap(),
        where: 'id = ?',
        whereArgs: [depense.id],
      );
      await chargerDepenses();
      return true;
    } catch (e) {
      _messageErreur = 'Erreur modification dépense : $e';
      return false;
    }
  }

  Future<bool> supprimerDepense(int id) async {
    try {
      final db = await DatabaseHelper.instance;
      await db.delete('depenses', where: 'id = ?', whereArgs: [id]);
      await chargerDepenses();
      return true;
    } catch (e) {
      _messageErreur = 'Erreur suppression dépense : $e';
      return false;
    }
  }

  Future<bool> attacherJustificatif(int depenseId, String chemin) async {
    try {
      final db = await DatabaseHelper.instance;
      await db.update(
        'depenses',
        {'justificatif_path': chemin},
        where: 'id = ?',
        whereArgs: [depenseId],
      );
      await chargerDepenses();
      return true;
    } catch (e) {
      _messageErreur = 'Erreur attachement justificatif : $e';
      return false;
    }
  }
}