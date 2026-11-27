/// Modèle Projet CEG.
import 'package:ceg_suivi/core/database.dart';
import 'package:ceg_suivi/data/models/utilisateur.dart';

class Projet {
  final int? id;
  final String reference;
  final String nom;
  final String? description;
  final double montantDemande;
  final double apport;
  final double montantCreditBancaire;
  final double montantCeg;
  final Region region;
  final Filiere filiere;
  final Fenetre fenetre;
  final StatutProjet statut;
  final int? organisationId;
  final int? createurId;
  final DateTime? dateCreation;
  final DateTime? dateModification;

  Projet({
    this.id,
    required this.reference,
    required this.nom,
    this.description,
    required this.montantDemande,
    required this.apport,
    required this.montantCreditBancaire,
    required this.montantCeg,
    required this.region,
    required this.filiere,
    required this.fenetre,
    required this.statut,
    this.organisationId,
    this.createurId,
    this.dateCreation,
    this.dateModification,
  });

  /// Vérifie si le montant CEG respecte le plafond de la fenêtre.
  bool get cegRespectePlafond {
    final plafond = montantCreditBancaire * fenetre.plafondCeGPourcentageDuCredit / 100;
    return montantCeg <= plafond;
  }

  /// Retourne la fenêtre déduite du montant demandé.
  static Fenetre fenetreDepuisMontant(double montant) {
    if (montant >= 120000000) {
      return Fenetre.f2;
    }
    return Fenetre.f1;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reference': reference,
      'nom': nom,
      'description': description,
      'montant_demande': montantDemande,
      'apport': apport,
      'montant_credit_bancaire': montantCreditBancaire,
      'montant_ceg': montantCeg,
      'region': region.toString().split('.').last,
      'filiere': filiere.toString().split('.').last,
      'fenetre': fenetre.toString().split('.').last,
      'statut': statut.toString().split('.').last,
      'organisation_id': organisationId,
      'createur_id': createurId,
      'date_creation': dateCreation?.toIso8601String(),
      'date_modification': dateModification?.toIso8601String(),
    };
  }

  factory Projet.fromMap(Map<String, dynamic> map) {
    return Projet(
      id: map['id'] as int?,
      reference: map['reference'] as String? ?? '',
      nom: map['nom'] as String? ?? '',
      description: map['description'] as String?,
      montantDemande: (map['montant_demande'] as num? ?? 0).toDouble(),
      apport: (map['apport'] as num? ?? 0).toDouble(),
      montantCreditBancaire: (map['montant_credit_bancaire'] as num? ?? 0).toDouble(),
      montantCeg: (map['montant_ceg'] as num? ?? 0).toDouble(),
      region: regionFromString(map['region'] as String? ?? 'niamey'),
      filiere: filiereFromString(map['filiere'] as String? ?? 'autres'),
      fenetre: fenetreFromString(map['fenetre'] as String? ?? 'f1'),
      statut: statutProjetFromString(map['statut'] as String? ?? 'brouillon'),
      organisationId: map['organisation_id'] as int?,
      createurId: map['createur_id'] as int?,
      dateCreation: map['date_creation'] != null
          ? DateTime.tryParse(map['date_creation'] as String)
          : null,
      dateModification: map['date_modification'] != null
          ? DateTime.tryParse(map['date_modification'] as String)
          : null,
    );
  }
}
