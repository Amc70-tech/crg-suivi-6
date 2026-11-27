import 'package:ceg_suivi/core/database.dart';
import 'package:ceg_suivi/data/models/projet.dart';
import 'package:flutter/foundation.dart';

/// Gestion des projets CEG.
class ProjetProvider extends ChangeNotifier {
  Projet? _projetActif;
  List<Projet> _projets = [];
  bool _charge = false;
  String? _messageErreur;

  Projet? get projetActif => _projetActif;
  List<Projet> get projets => _projets;
  bool get charge => _charge;
  String? get messageErreur => _messageErreur;

  /// Charge tous les projets depuis la base.
  Future<void> chargerProjets() async {
    _charge = true;
    notifyListeners();
    try {
      final db = await DatabaseHelper.instance;
      final liste = await db.query('projets', orderBy: 'date_creation DESC');
      _projets = liste.map((m) => Projet.fromMap(m)).toList();
    } catch (e) {
      _messageErreur = 'Erreur chargement projets : $e';
    } finally {
      _charge = false;
      notifyListeners();
    }
  }

  /// Définit le projet actif.
  void setProjetActif(Projet? projet) {
    _projetActif = projet;
    notifyListeners();
  }

  /// Charge un projet par son ID.
  Future<Projet?> chargerProjetParId(int id) async {
    try {
      final db = await DatabaseHelper.instance;
      final liste = await db.query('projets', where: 'id = ?', whereArgs: [id]);
      if (liste.isNotEmpty) {
        final projet = Projet.fromMap(liste.first);
        _projetActif = projet;
        notifyListeners();
        return projet;
      }
    } catch (e) {
      _messageErreur = 'Erreur chargement projet : $e';
    }
    return null;
  }

  /// Crée ou met à jour un projet.
  Future<int?> enregistrerProjet(Projet projet) async {
    try {
      final db = await DatabaseHelper.instance;
      if (projet.id == null) {
        final id = await db.insert('projets', projet.toMap());
        await chargerProjets();
        return id;
      } else {
        await db.update(
          'projets',
          projet.toMap(),
          where: 'id = ?',
          whereArgs: [projet.id],
        );
        await chargerProjets();
        return projet.id;
      }
    } catch (e) {
      _messageErreur = 'Erreur sauvegarde projet : $e';
      return null;
    }
  }
}
