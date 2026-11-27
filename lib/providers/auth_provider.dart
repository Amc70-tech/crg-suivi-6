import 'package:ceg_suivi/core/database.dart';
import 'package:ceg_suivi/core/services/crypto_helper.dart';
import 'package:ceg_suivi/data/models/utilisateur.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

/// Gestion de l'authentification et des utilisateurs (DB + SharedPreferences).
class AuthProvider extends ChangeNotifier {
  Utilisateur? _utilisateur;
  List<Utilisateur> _utilisateurs = [];
  bool _charge = false;
  String? _messageErreur;
  final SharedPreferences? _prefs;

  AuthProvider([this._prefs]);

  Utilisateur? get utilisateur => _utilisateur;
  List<Utilisateur> get utilisateurs => _utilisateurs;
  bool get estConnecte => _utilisateur != null;
  bool get charge => _charge;
  String? get messageErreur => _messageErreur;
  RoleUtilisateur? get role => _utilisateur?.role;
  bool get estAdmin => _utilisateur?.role == RoleUtilisateur.administrateur;

  /// Initialise l'authentification depuis le stockage local.
  Future<void> initialiser() async {
    _charge = true;
    notifyListeners();
    try {
      final prefs = _prefs ?? await SharedPreferences.getInstance();
      final userId = prefs.getInt('user_id');
      if (userId != null) {
        final db = await DatabaseHelper.instance;
        final liste = await db.query('utilisateurs', where: 'id = ?', whereArgs: [userId]);
        if (liste.isNotEmpty) {
          _utilisateur = Utilisateur.fromMap(liste.first);
        }
      }
    } catch (e) {
      _messageErreur = 'Erreur initialisation : $e';
    } finally {
      _charge = false;
      notifyListeners();
    }
  }

  /// Connexion utilisateur (vérification en base).
  Future<bool> connecter(String email, String motDePasse) async {
    _charge = true;
    _messageErreur = null;
    notifyListeners();
    try {
      final hash = CryptoHelper.md5(motDePasse);
      final db = await DatabaseHelper.instance;
      final liste = await db.query(
        'utilisateurs',
        where: 'email = ? AND mot_de_passe_hash = ? AND actif = 1',
        whereArgs: [email, hash],
      );
      if (liste.isNotEmpty) {
        _utilisateur = Utilisateur.fromMap(liste.first);
        final prefs = _prefs ?? await SharedPreferences.getInstance();
        await prefs.setInt('user_id', _utilisateur!.id!);
        notifyListeners();
        return true;
      } else {
        _messageErreur = 'Email ou mot de passe incorrect.';
        return false;
      }
    } catch (e) {
      _messageErreur = 'Erreur de connexion : $e';
      return false;
    } finally {
      _charge = false;
      notifyListeners();
    }
  }

  /// Déconnexion.
  Future<void> deconnecter() async {
    _utilisateur = null;
    _messageErreur = null;
    try {
      final prefs = _prefs ?? await SharedPreferences.getInstance();
      await prefs.remove('user_id');
    } catch (_) {}
    notifyListeners();
  }

  /// Charge tous les utilisateurs (Admin).
  Future<void> chargerUtilisateurs() async {
    _charge = true;
    notifyListeners();
    try {
      final db = await DatabaseHelper.instance;
      final liste = await db.query('utilisateurs', orderBy: 'nom ASC');
      _utilisateurs = liste.map((m) => Utilisateur.fromMap(m)).toList();
    } catch (e) {
      _messageErreur = 'Erreur chargement utilisateurs : $e';
    } finally {
      _charge = false;
      notifyListeners();
    }
  }

  /// Crée un utilisateur (Admin).
  Future<bool> creerUtilisateur({
    required String email,
    required String motDePasse,
    required String nom,
    required String prenom,
    required RoleUtilisateur role,
    required Region region,
    String? telephone,
  }) async {
    _messageErreur = null;
    try {
      final db = await DatabaseHelper.instance;
      final hash = CryptoHelper.md5(motDePasse);
      await db.insert('utilisateurs', {
        'email': email,
        'mot_de_passe_hash': hash,
        'nom': nom,
        'prenom': prenom,
        'role': role.toString().split('.').last,
        'region': region.toString().split('.').last,
        'telephone': telephone,
        'actif': 1,
        'date_creation': DateTime.now().toIso8601String(),
      });
      await chargerUtilisateurs();
      return true;
    } catch (e) {
      _messageErreur = 'Erreur création utilisateur : $e';
      return false;
    }
  }

  /// Modifie un utilisateur (Admin).
  Future<bool> modifierUtilisateur(Utilisateur u, {String? motDePasse}) async {
    _messageErreur = null;
    try {
      final db = await DatabaseHelper.instance;
      final map = u.toMap();
      if (motDePasse != null && motDePasse.isNotEmpty) {
        map['mot_de_passe_hash'] = CryptoHelper.md5(motDePasse);
      }
      map.remove('id');
      await db.update('utilisateurs', map, where: 'id = ?', whereArgs: [u.id]);
      await chargerUtilisateurs();
      return true;
    } catch (e) {
      _messageErreur = 'Erreur modification utilisateur : $e';
      return false;
    }
  }

  /// Supprime un utilisateur (Admin).
  Future<bool> supprimerUtilisateur(int id) async {
    _messageErreur = null;
    try {
      final db = await DatabaseHelper.instance;
      await db.delete('utilisateurs', where: 'id = ?', whereArgs: [id]);
      await chargerUtilisateurs();
      return true;
    } catch (e) {
      _messageErreur = 'Erreur suppression utilisateur : $e';
      return false;
    }
  }
}