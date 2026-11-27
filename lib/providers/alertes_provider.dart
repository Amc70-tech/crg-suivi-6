import 'package:ceg_suivi/core/database.dart';
import 'package:ceg_suivi/data/models/depense.dart';
import 'package:flutter/foundation.dart';

/// Gestion des alertes de contrôle.
class AlertesProvider extends ChangeNotifier {
  List<Alerte> _alertes = [];
  bool _charge = false;
  String? _messageErreur;

  List<Alerte> get alertes => _alertes;
  List<Alerte> get alertesNonLues => _alertes.where((a) => !a.lue).toList();
  bool get charge => _charge;
  String? get messageErreur => _messageErreur;
  int get nbNonLues => alertesNonLues.length;

  Future<void> chargerAlertes({int? projetId}) async {
    _charge = true;
    notifyListeners();
    try {
      final db = await DatabaseHelper.instance;
      final liste = await db.query(
        'alertes',
        where: projetId != null ? 'projet_id = ?' : null,
        whereArgs: projetId != null ? [projetId] : null,
        orderBy: 'date_creation DESC',
      );
      _alertes = liste.map((m) => Alerte.fromMap(m)).toList();
    } catch (e) {
      _messageErreur = 'Erreur chargement alertes : $e';
    } finally {
      _charge = false;
      notifyListeners();
    }
  }

  Future<void> marquerLue(int alerteId) async {
    try {
      final db = await DatabaseHelper.instance;
      await db.update(
        'alertes',
        {'lue': 1},
        where: 'id = ?',
        whereArgs: [alerteId],
      );
      await chargerAlertes();
    } catch (e) {
      _messageErreur = 'Erreur marquage alerte : $e';
    }
  }

  Future<void> ajouterAlerte(Alerte alerte) async {
    try {
      final db = await DatabaseHelper.instance;
      await db.insert('alertes', alerte.toMap());
      await chargerAlertes();
    } catch (e) {
      _messageErreur = 'Erreur ajout alerte : $e';
    }
  }
}
