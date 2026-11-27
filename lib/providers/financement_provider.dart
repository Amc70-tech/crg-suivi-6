import 'package:ceg_suivi/core/database.dart';
import 'package:ceg_suivi/core/services/formatters.dart';
import 'package:ceg_suivi/data/models/convention.dart';
import 'package:ceg_suivi/data/models/accord_credit_ifp.dart';
import 'package:ceg_suivi/data/models/plan_financement.dart';
import 'package:ceg_suivi/data/models/utilisateur.dart';
import 'package:ceg_suivi/providers/projet_provider.dart';
import 'package:flutter/foundation.dart';

/// Résultat du calcul des règles de fenêtre (hypothèses H1-H5).
class ResultatReglesFenetre {
  final bool valide;
  final List<String> alertes;
  final List<String> infos;

  ResultatReglesFenetre({
    required this.valide,
    this.alertes = const [],
    this.infos = const [],
  });
}

/// Gère le dossier de financement acquis et le plan de financement consolidé.
class FinancementProvider extends ChangeNotifier {
  Convention? _convention;
  AccordCreditIFP? _accordCredit;
  PlanFinancement? _planFinancement;
  List<LigneBudget> _lignes = [];
  ResultatReglesFenetre _regles = ResultatReglesFenetre(valide: true);
  String? _messageErreur;
  bool _charge = false;

  /// Référence vers le projet provider pour connaître la fenêtre active.
  ProjetProvider? _projetProvider;

  Convention? get convention => _convention;
  AccordCreditIFP? get accordCredit => _accordCredit;
  PlanFinancement? get planFinancement => _planFinancement;
  List<LigneBudget> get lignes => _lignes;
  ResultatReglesFenetre get regles => _regles;
  String? get messageErreur => _messageErreur;
  bool get charge => _charge;

  /// Montant total du financement : apport + crédit + CEG.
  double get montantTotalFinancement {
    final a = _convention?.montantApport ?? 0;
    final c = _convention?.montantCreditIfp ?? 0;
    final e = _convention?.montantCeg ?? 0;
    return a + c + e;
  }

  /// Montant du CEG utilisé (somme des lignes budgétaires source_ceg).
  double get cegUtilise {
    return _lignes.fold(0, (s, l) => s + l.montant);
  }

  /// Fenêtre déduite du projet actif.
  Fenetre get fenetreActuelle {
    if (_projetProvider?.projetActif != null) {
      return _projetProvider!.projetActif!.fenetre;
    }
    return Fenetre.f1;
  }

  void lierProjetProvider(ProjetProvider pp) {
    _projetProvider = pp;
  }

  void _setErreur(String? m) {
    _messageErreur = m;
    notifyListeners();
  }

  Future<void> chargerFinancement(int projetId) async {
    _charge = true;
    notifyListeners();
    try {
      final db = await DatabaseHelper.instance;

      final cListe = await db.query(
        'conventions',
        where: 'projet_id = ?',
        whereArgs: [projetId],
      );
      if (cListe.isNotEmpty) {
        _convention = Convention.fromMap(cListe.first);

        final aListe = await db.query(
          'accords_credit_ifp',
          where: 'convention_id = ?',
          whereArgs: [_convention!.id],
        );
        if (aListe.isNotEmpty) {
          _accordCredit = AccordCreditIFP.fromMap(aListe.first);
        }

        final pListe = await db.query(
          'plans_financement',
          where: 'convention_id = ?',
          whereArgs: [_convention!.id],
        );
        if (pListe.isNotEmpty) {
          _planFinancement = PlanFinancement.fromMap(pListe.first);

          final lListe = await db.query(
            'lignes_budget',
            where: 'plan_financement_id = ?',
            whereArgs: [_planFinancement!.id],
          );
          _lignes = lListe.map((m) => LigneBudget.fromMap(m)).toList();
        }
      }

      _evaluerRegles();
    } catch (e) {
      _messageErreur = 'Erreur chargement financement : $e';
    } finally {
      _charge = false;
      notifyListeners();
    }
  }

  /// Évalue les règles de contrôle H1-H5 sur le financement.
  void _evaluerRegles() {
    final alertes = <String>[];
    final infos = <String>[];
    bool valide = true;

    if (_convention != null && _projetProvider?.projetActif != null) {
      final projet = _projetProvider!.projetActif!;
      final convention = _convention!;

      // H1 : CEG <= plafond fenêtre
      final plafond = projet.montantCreditBancaire *
          projet.fenetre.plafondCeGPourcentageDuCredit /
          100;
      if (convention.montantCeg > plafond) {
        alertes.add('H1: Le montant CEG (${Formatters.fcfa(convention.montantCeg)}) dépasse le plafond (${Formatters.fcfa(plafond)}).');
        valide = false;
      } else {
        infos.add('H1: Montant CEG dans les limites de la fenêtre ${projet.fenetre.libelle}.');
      }

      // H2 : Apport minimum
      double apportMin;
      if (projet.fenetre == Fenetre.f1) {
        apportMin = projet.montantDemande * 0.10;
      } else {
        apportMin = projet.montantDemande * 0.15;
      }
      if (convention.montantApport < apportMin) {
        alertes.add('H2: Apport (${Formatters.fcfa(convention.montantApport)}) inférieur au minimum (${Formatters.fcfa(apportMin)}).');
        valide = false;
      } else {
        infos.add('H2: Apport conforme au minimum requis.');
      }

      // H3 : Cohérence total
      final totalCalcule = convention.montantApport +
          convention.montantCreditIfp +
          convention.montantCeg;
      if ((totalCalcule - projet.montantDemande).abs() > 1) {
        alertes.add('H3: Total financement (${Formatters.fcfa(totalCalcule)}) incohérent avec montant demandé (${Formatters.fcfa(projet.montantDemande)}).');
        valide = false;
      } else {
        infos.add('H3: Montant total cohérent.');
      }
    }

    _regles = ResultatReglesFenetre(valide: valide, alertes: alertes, infos: infos);
    notifyListeners();
  }
}
