import 'package:ceg_suivi/core/database.dart';
import 'package:ceg_suivi/data/models/plan_financement.dart';
import 'package:flutter/foundation.dart';

/// Gestion des lignes budgétaires d'un plan de financement.
class LignesBudgetProvider extends ChangeNotifier {
  int? _planFinancementId;
  List<LigneBudget> _lignes = [];
  bool _charge = false;
  String? _messageErreur;

  LignesBudgetProvider({required int planFinancementId}) : _planFinancementId = planFinancementId;

  List<LigneBudget> get lignes => _lignes;
  bool get charge => _charge;
  String? get messageErreur => _messageErreur;

  double get totalLignes => _lignes.fold(0, (s, l) => s + l.montant);

  double get totalCeg => _lignes
      .where((l) => l.sourceFinancement == 'CEG')
      .fold(0, (s, l) => s + l.montant);

  double get totalApport => _lignes
      .where((l) => l.sourceFinancement == 'APPORT')
      .fold(0, (s, l) => s + l.montant);

  double get totalCreditIfp => _lignes
      .where((l) => l.sourceFinancement == 'CREDIT_IFP')
      .fold(0, (s, l) => s + l.montant);

  void lierPlanFinancement(int id) {
    _planFinancementId = id;
    chargerLignes();
  }

  Future<void> chargerLignes() async {
    if (_planFinancementId == null) return;
    _charge = true;
    notifyListeners();
    try {
      final db = await DatabaseHelper.instance;
      final liste = await db.query(
        'lignes_budget',
        where: 'plan_financement_id = ?',
        whereArgs: [_planFinancementId],
        orderBy: 'code ASC',
      );
      _lignes = liste.map((m) => LigneBudget.fromMap(m)).toList();
    } catch (e) {
      _messageErreur = 'Erreur chargement lignes budgétaires : $e';
    } finally {
      _charge = false;
      notifyListeners();
    }
  }

  Future<int?> ajouterLigne(LigneBudget ligne) async {
    if (_planFinancementId == null) return null;
    try {
      final db = await DatabaseHelper.instance;
      final id = await db.insert('lignes_budget', ligne.toMap());
      await chargerLignes();
      return id;
    } catch (e) {
      _messageErreur = 'Erreur ajout ligne : $e';
      return null;
    }
  }
}
