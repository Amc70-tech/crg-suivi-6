import 'package:ceg_suivi/core/database.dart';
import 'package:ceg_suivi/data/models/tranche.dart';
import 'package:flutter/foundation.dart';

/// Gestion des tranches et décaissements d'un plan de financement.
class TranchesProvider extends ChangeNotifier {
  int? _planFinancementId;
  List<Tranche> _tranches = [];
  List<Decaissement> _decaissements = [];
  bool _charge = false;
  String? _messageErreur;

  TranchesProvider({required int planFinancementId}) : _planFinancementId = planFinancementId;

  List<Tranche> get tranches => _tranches;
  List<Decaissement> get decaissements => _decaissements;
  bool get charge => _charge;
  String? get messageErreur => _messageErreur;

  double get totalPrevu => _tranches.fold(0, (s, t) => s + t.montantPrevu);
  double get totalVerse => _tranches.fold(0, (s, t) => s + t.montantVerse);
  double get resteAVerser => totalPrevu - totalVerse;

  void lierPlanFinancement(int id) {
    _planFinancementId = id;
    chargerTranches();
  }

  Future<void> chargerTranches() async {
    if (_planFinancementId == null) return;
    _charge = true;
    notifyListeners();
    try {
      final db = await DatabaseHelper.instance;
      final tListe = await db.query(
        'tranches',
        where: 'plan_financement_id = ?',
        whereArgs: [_planFinancementId],
        orderBy: 'numero ASC',
      );
      _tranches = tListe.map((m) => Tranche.fromMap(m)).toList();

      // Charger les décaissements de toutes les tranches
      final decListe = await db.query(
        'decaissements',
        orderBy: 'date_decaissement DESC',
      );
      _decaissements = decListe.map((m) => Decaissement.fromMap(m)).toList();
    } catch (e) {
      _messageErreur = 'Erreur chargement tranches : $e';
    } finally {
      _charge = false;
      notifyListeners();
    }
  }

  Future<int?> ajouterTranche(Tranche tranche) async {
    if (_planFinancementId == null) return null;
    try {
      final db = await DatabaseHelper.instance;
      final id = await db.insert('tranches', tranche.toMap());
      await chargerTranches();
      return id;
    } catch (e) {
      _messageErreur = 'Erreur ajout tranche : $e';
      return null;
    }
  }
}
