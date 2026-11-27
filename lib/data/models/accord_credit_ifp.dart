/// Modèle Accord de crédit IFP.
import 'package:ceg_suivi/core/database.dart';

class AccordCreditIFP {
  final int? id;
  final String numero;
  final int conventionId;
  final double montant;
  final double tauxInteret;
  final int dureeMois;
  final DateTime dateAccord;
  final DateTime? dateEcheance;
  final String? justificatifPath;
  final bool estActive;
  final DateTime? dateCreation;

  AccordCreditIFP({
    this.id,
    required this.numero,
    required this.conventionId,
    required this.montant,
    required this.tauxInteret,
    required this.dureeMois,
    required this.dateAccord,
    this.dateEcheance,
    this.justificatifPath,
    this.estActive = true,
    this.dateCreation,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'numero': numero,
      'convention_id': conventionId,
      'montant': montant,
      'taux_interet': tauxInteret,
      'duree_mois': dureeMois,
      'date_accord': dateAccord.toIso8601String(),
      'date_echeance': dateEcheance?.toIso8601String(),
      'justificatif_path': justificatifPath,
      'est_active': estActive ? 1 : 0,
      'date_creation': dateCreation?.toIso8601String(),
    };
  }

  factory AccordCreditIFP.fromMap(Map<String, dynamic> map) {
    return AccordCreditIFP(
      id: map['id'] as int?,
      numero: map['numero'] as String? ?? '',
      conventionId: map['convention_id'] as int? ?? 0,
      montant: (map['montant'] as num? ?? 0).toDouble(),
      tauxInteret: (map['taux_interet'] as num? ?? 0).toDouble(),
      dureeMois: map['duree_mois'] as int? ?? 0,
      dateAccord: map['date_accord'] != null
          ? DateTime.tryParse(map['date_accord'] as String) ?? DateTime.now()
          : DateTime.now(),
      dateEcheance: map['date_echeance'] != null
          ? DateTime.tryParse(map['date_echeance'] as String)
          : null,
      justificatifPath: map['justificatif_path'] as String?,
      estActive: (map['est_active'] as int? ?? 1) == 1,
      dateCreation: map['date_creation'] != null
          ? DateTime.tryParse(map['date_creation'] as String)
          : null,
    );
  }
}
