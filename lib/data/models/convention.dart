/// Modèle Convention de financement.
import 'package:ceg_suivi/core/database.dart';
import 'package:ceg_suivi/data/models/utilisateur.dart';

class Convention {
  final int? id;
  final String numero;
  final int projetId;
  final double montantApport;
  final double montantCreditIfp;
  final double montantCeg;
  final DateTime dateSignature;
  final DateTime? dateEcheance;
  final String? justificatifPath;
  final bool estActive;
  final DateTime? dateCreation;

  Convention({
    this.id,
    required this.numero,
    required this.projetId,
    required this.montantApport,
    required this.montantCreditIfp,
    required this.montantCeg,
    required this.dateSignature,
    this.dateEcheance,
    this.justificatifPath,
    this.estActive = true,
    this.dateCreation,
  });

  double get montantTotal => montantApport + montantCreditIfp + montantCeg;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'numero': numero,
      'projet_id': projetId,
      'montant_apport': montantApport,
      'montant_credit_ifp': montantCreditIfp,
      'montant_ceg': montantCeg,
      'date_signature': dateSignature.toIso8601String(),
      'date_echeance': dateEcheance?.toIso8601String(),
      'justificatif_path': justificatifPath,
      'est_active': estActive ? 1 : 0,
      'date_creation': dateCreation?.toIso8601String(),
    };
  }

  factory Convention.fromMap(Map<String, dynamic> map) {
    return Convention(
      id: map['id'] as int?,
      numero: map['numero'] as String? ?? '',
      projetId: map['projet_id'] as int? ?? 0,
      montantApport: (map['montant_apport'] as num? ?? 0).toDouble(),
      montantCreditIfp: (map['montant_credit_ifp'] as num? ?? 0).toDouble(),
      montantCeg: (map['montant_ceg'] as num? ?? 0).toDouble(),
      dateSignature: map['date_signature'] != null
          ? DateTime.tryParse(map['date_signature'] as String) ?? DateTime.now()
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
