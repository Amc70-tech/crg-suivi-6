/// Modèle Tranche de décaissement.
import 'package:ceg_suivi/core/database.dart';

/// Statuts de tranche.
enum StatutTranche { prevue, enCours, versee, cloturee, annulee }

extension StatutTrancheExtension on StatutTranche {
  String get libelle {
    switch (this) {
      case StatutTranche.prevue:
        return 'Prévue';
      case StatutTranche.enCours:
        return 'En cours';
      case StatutTranche.versee:
        return 'Versée';
      case StatutTranche.cloturee:
        return 'Cloturée';
      case StatutTranche.annulee:
        return 'Annulée';
    }
  }

  static StatutTranche fromString(String s) {
    switch (s.toLowerCase()) {
      case 'prevue':
        return StatutTranche.prevue;
      case 'encours':
      case 'en_cours':
        return StatutTranche.enCours;
      case 'versee':
      case 'versée':
        return StatutTranche.versee;
      case 'cloturee':
      case 'cloturée':
        return StatutTranche.cloturee;
      case 'annulee':
      case 'annulée':
        return StatutTranche.annulee;
      default:
        return StatutTranche.prevue;
    }
  }
}

class Tranche {
  final int? id;
  final int planFinancementId;
  final int numero;
  final double montantPrevu;
  final double montantVerse;
  final StatutTranche statut;
  final DateTime? datePrevue;
  final DateTime? dateReelle;
  final double completitude; // 0.0 à 1.0
  final String? justificatifPath;
  final DateTime? dateCreation;

  Tranche({
    this.id,
    required this.planFinancementId,
    required this.numero,
    required this.montantPrevu,
    this.montantVerse = 0.0,
    required this.statut,
    this.datePrevue,
    this.dateReelle,
    this.completitude = 0.0,
    this.justificatifPath,
    this.dateCreation,
  });

  double get resteAVerser => montantPrevu - montantVerse;

  bool get estComplete => completitude >= 1.0;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'plan_financement_id': planFinancementId,
      'numero': numero,
      'montant_prevu': montantPrevu,
      'montant_verse': montantVerse,
      'statut': statut.toString().split('.').last,
      'date_prevue': datePrevue?.toIso8601String(),
      'date_reelle': dateReelle?.toIso8601String(),
      'completitude': completitude,
      'justificatif_path': justificatifPath,
      'date_creation': dateCreation?.toIso8601String(),
    };
  }

  factory Tranche.fromMap(Map<String, dynamic> map) {
    return Tranche(
      id: map['id'] as int?,
      planFinancementId: map['plan_financement_id'] as int? ?? 0,
      numero: map['numero'] as int? ?? 0,
      montantPrevu: (map['montant_prevu'] as num? ?? 0).toDouble(),
      montantVerse: (map['montant_verse'] as num? ?? 0).toDouble(),
      statut: statutTrancheFromString(map['statut'] as String? ?? 'prevue'),
      datePrevue: map['date_prevue'] != null
          ? DateTime.tryParse(map['date_prevue'] as String)
          : null,
      dateReelle: map['date_reelle'] != null
          ? DateTime.tryParse(map['date_reelle'] as String)
          : null,
      completitude: (map['completitude'] as num? ?? 0).toDouble(),
      justificatifPath: map['justificatif_path'] as String?,
      dateCreation: map['date_creation'] != null
          ? DateTime.tryParse(map['date_creation'] as String)
          : null,
    );
  }
}

/// Décaissement associé à une tranche.
class Decaissement {
  final int? id;
  final int trancheId;
  final double montant;
  final DateTime dateDecaissement;
  final String? justificatifPath;
  final String? statut; // 'planifie', 'effectue', 'annule'
  final DateTime? dateCreation;

  Decaissement({
    this.id,
    required this.trancheId,
    required this.montant,
    required this.dateDecaissement,
    this.justificatifPath,
    this.statut,
    this.dateCreation,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tranche_id': trancheId,
      'montant': montant,
      'date_decaissement': dateDecaissement.toIso8601String(),
      'justificatif_path': justificatifPath,
      'statut': statut,
      'date_creation': dateCreation?.toIso8601String(),
    };
  }

  factory Decaissement.fromMap(Map<String, dynamic> map) {
    return Decaissement(
      id: map['id'] as int?,
      trancheId: map['tranche_id'] as int? ?? 0,
      montant: (map['montant'] as num? ?? 0).toDouble(),
      dateDecaissement: map['date_decaissement'] != null
          ? DateTime.tryParse(map['date_decaissement'] as String) ?? DateTime.now()
          : DateTime.now(),
      justificatifPath: map['justificatif_path'] as String?,
      statut: map['statut'] as String?,
      dateCreation: map['date_creation'] != null
          ? DateTime.tryParse(map['date_creation'] as String)
          : null,
    );
  }
}

// Fonction top-level de conversion (contourne limitation enum < Dart 3.5).
StatutTranche statutTrancheFromString(String s) {
  switch (s.toLowerCase()) {
    case 'encours':
    case 'en_cours': return StatutTranche.enCours;
    case 'versee':
    case 'versée': return StatutTranche.versee;
    case 'cloturee':
    case 'cloturée': return StatutTranche.cloturee;
    case 'annulee':
    case 'annulée': return StatutTranche.annulee;
    default: return StatutTranche.prevue;
  }
}
