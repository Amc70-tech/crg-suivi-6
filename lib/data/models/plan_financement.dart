/// Modèle Plan de financement.
import 'package:ceg_suivi/core/database.dart';

class PlanFinancement {
  final int? id;
  final String reference;
  final int conventionId;
  final double montantTotal;
  final double montantCeg;
  final double apport;
  final double creditIfp;
  final bool estApprouve;
  final DateTime? dateApprobation;
  final DateTime? dateCreation;

  PlanFinancement({
    this.id,
    required this.reference,
    required this.conventionId,
    required this.montantTotal,
    required this.montantCeg,
    required this.apport,
    required this.creditIfp,
    this.estApprouve = false,
    this.dateApprobation,
    this.dateCreation,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reference': reference,
      'convention_id': conventionId,
      'montant_total': montantTotal,
      'montant_ceg': montantCeg,
      'apport': apport,
      'credit_ifp': creditIfp,
      'est_approuve': estApprouve ? 1 : 0,
      'date_approbation': dateApprobation?.toIso8601String(),
      'date_creation': dateCreation?.toIso8601String(),
    };
  }

  factory PlanFinancement.fromMap(Map<String, dynamic> map) {
    return PlanFinancement(
      id: map['id'] as int?,
      reference: map['reference'] as String? ?? '',
      conventionId: map['convention_id'] as int? ?? 0,
      montantTotal: (map['montant_total'] as num? ?? 0).toDouble(),
      montantCeg: (map['montant_ceg'] as num? ?? 0).toDouble(),
      apport: (map['apport'] as num? ?? 0).toDouble(),
      creditIfp: (map['credit_ifp'] as num? ?? 0).toDouble(),
      estApprouve: (map['est_approuve'] as int? ?? 0) == 1,
      dateApprobation: map['date_approbation'] != null
          ? DateTime.tryParse(map['date_approbation'] as String)
          : null,
      dateCreation: map['date_creation'] != null
          ? DateTime.tryParse(map['date_creation'] as String)
          : null,
    );
  }
}

/// Ligne budgétaire d'un plan de financement.
class LigneBudget {
  final int? id;
  final int planFinancementId;
  final String code;
  final String libelle;
  final double montant;
  final String sourceFinancement; // 'CEG', 'APPORT', 'CREDIT_IFP', 'AUTRE'
  final String? justificatifPath;
  final bool estValide;
  final DateTime? dateCreation;

  LigneBudget({
    this.id,
    required this.planFinancementId,
    required this.code,
    required this.libelle,
    required this.montant,
    required this.sourceFinancement,
    this.justificatifPath,
    this.estValide = true,
    this.dateCreation,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'plan_financement_id': planFinancementId,
      'code': code,
      'libelle': libelle,
      'montant': montant,
      'source_financement': sourceFinancement,
      'justificatif_path': justificatifPath,
      'est_valide': estValide ? 1 : 0,
      'date_creation': dateCreation?.toIso8601String(),
    };
  }

  factory LigneBudget.fromMap(Map<String, dynamic> map) {
    return LigneBudget(
      id: map['id'] as int?,
      planFinancementId: map['plan_financement_id'] as int? ?? 0,
      code: map['code'] as String? ?? '',
      libelle: map['libelle'] as String? ?? '',
      montant: (map['montant'] as num? ?? 0).toDouble(),
      sourceFinancement: map['source_financement'] as String? ?? 'AUTRE',
      justificatifPath: map['justificatif_path'] as String?,
      estValide: (map['est_valide'] as int? ?? 1) == 1,
      dateCreation: map['date_creation'] != null
          ? DateTime.tryParse(map['date_creation'] as String)
          : null,
    );
  }
}
