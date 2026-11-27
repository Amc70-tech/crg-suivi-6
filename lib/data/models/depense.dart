/// Modèle Dépense.
import 'package:ceg_suivi/core/database.dart';

/// Statuts de dépense.
enum StatutDepense { saisie, verifiee, approuvee, payee, rejetee }

extension StatutDepenseExtension on StatutDepense {
  String get libelle {
    switch (this) {
      case StatutDepense.saisie:
        return 'Saisie';
      case StatutDepense.verifiee:
        return 'Verifiée';
      case StatutDepense.approuvee:
        return 'Approuvée';
      case StatutDepense.payee:
        return 'Payée';
      case StatutDepense.rejetee:
        return 'Rejetée';
    }
  }

  static StatutDepense fromString(String s) {
    switch (s.toLowerCase()) {
      case 'saisie':
        return StatutDepense.saisie;
      case 'verifiee':
      case 'verifiée':
        return StatutDepense.verifiee;
      case 'approuvee':
      case 'approuvée':
        return StatutDepense.approuvee;
      case 'payee':
      case 'payée':
        return StatutDepense.payee;
      case 'rejetee':
      case 'rejetée':
        return StatutDepense.rejetee;
      default:
        return StatutDepense.saisie;
    }
  }
}

class Depense {
  final int? id;
  final int projetId;
  final int? ligneBudgetId;
  final String libelle;
  final double montant;
  final String sourceFinancement; // 'CEG', 'APPORT', 'CREDIT_IFP', 'AUTRE'
  final StatutDepense statut;
  final DateTime dateDepense;
  final String? justificatifPath;
  final String? numeroFacture;
  final String? fournisseur;
  final DateTime? dateCreation;

  Depense({
    this.id,
    required this.projetId,
    this.ligneBudgetId,
    required this.libelle,
    required this.montant,
    required this.sourceFinancement,
    required this.statut,
    required this.dateDepense,
    this.justificatifPath,
    this.numeroFacture,
    this.fournisseur,
    this.dateCreation,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'projet_id': projetId,
      'ligne_budget_id': ligneBudgetId,
      'libelle': libelle,
      'montant': montant,
      'source_financement': sourceFinancement,
      'statut': statut.toString().split('.').last,
      'date_depense': dateDepense.toIso8601String(),
      'justificatif_path': justificatifPath,
      'numero_facture': numeroFacture,
      'fournisseur': fournisseur,
      'date_creation': dateCreation?.toIso8601String(),
    };
  }

  factory Depense.fromMap(Map<String, dynamic> map) {
    return Depense(
      id: map['id'] as int?,
      projetId: map['projet_id'] as int? ?? 0,
      ligneBudgetId: map['ligne_budget_id'] as int?,
      libelle: map['libelle'] as String? ?? '',
      montant: (map['montant'] as num? ?? 0).toDouble(),
      sourceFinancement: map['source_financement'] as String? ?? 'AUTRE',
      statut: statutDepenseFromString(map['statut'] as String? ?? 'saisie'),
      dateDepense: map['date_depense'] != null
          ? DateTime.tryParse(map['date_depense'] as String) ?? DateTime.now()
          : DateTime.now(),
      justificatifPath: map['justificatif_path'] as String?,
      numeroFacture: map['numero_facture'] as String?,
      fournisseur: map['fournisseur'] as String?,
      dateCreation: map['date_creation'] != null
          ? DateTime.tryParse(map['date_creation'] as String)
          : null,
    );
  }
}

/// Règle de contrôle H1-H8.
class RegleControle {
  final int? id;
  final String cle; // h1..h8
  final String libelle;
  final bool active;
  final double seuil;
  final String? messageAlerte;
  final DateTime? dateCreation;
  final DateTime? dateModification;

  RegleControle({
    this.id,
    required this.cle,
    required this.libelle,
    this.active = true,
    this.seuil = 0.0,
    this.messageAlerte,
    this.dateCreation,
    this.dateModification,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cle': cle,
      'libelle': libelle,
      'active': active ? 1 : 0,
      'seuil': seuil,
      'message_alerte': messageAlerte,
      'date_creation': dateCreation?.toIso8601String(),
      'date_modification': dateModification?.toIso8601String(),
    };
  }

  factory RegleControle.fromMap(Map<String, dynamic> map) {
    return RegleControle(
      id: map['id'] as int?,
      cle: map['cle'] as String? ?? '',
      libelle: map['libelle'] as String? ?? '',
      active: (map['active'] as int? ?? 1) == 1,
      seuil: (map['seuil'] as num? ?? 0).toDouble(),
      messageAlerte: map['message_alerte'] as String?,
      dateCreation: map['date_creation'] != null
          ? DateTime.tryParse(map['date_creation'] as String)
          : null,
      dateModification: map['date_modification'] != null
          ? DateTime.tryParse(map['date_modification'] as String)
          : null,
    );
  }
}

/// Alerte générée par les règles de contrôle.
class Alerte {
  final int? id;
  final String regleCle;
  final String message;
  final String niveau; // 'info', 'warning', 'error'
  final int? projetId;
  final bool lue;
  final DateTime dateCreation;

  Alerte({
    this.id,
    required this.regleCle,
    required this.message,
    required this.niveau,
    this.projetId,
    this.lue = false,
    required this.dateCreation,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'regle_cle': regleCle,
      'message': message,
      'niveau': niveau,
      'projet_id': projetId,
      'lue': lue ? 1 : 0,
      'date_creation': dateCreation.toIso8601String(),
    };
  }

  factory Alerte.fromMap(Map<String, dynamic> map) {
    return Alerte(
      id: map['id'] as int?,
      regleCle: map['regle_cle'] as String? ?? '',
      message: map['message'] as String? ?? '',
      niveau: map['niveau'] as String? ?? 'info',
      projetId: map['projet_id'] as int?,
      lue: (map['lue'] as int? ?? 0) == 1,
      dateCreation: map['date_creation'] != null
          ? DateTime.tryParse(map['date_creation'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

// Fonction top-level de conversion (contourne limitation enum < Dart 3.5).
StatutDepense statutDepenseFromString(String s) {
  switch (s.toLowerCase()) {
    case 'verifiee':
    case 'verifiée': return StatutDepense.verifiee;
    case 'approuvee':
    case 'approuvée': return StatutDepense.approuvee;
    case 'payee':
    case 'payée': return StatutDepense.payee;
    case 'rejetee':
    case 'rejetée': return StatutDepense.rejetee;
    default: return StatutDepense.saisie;
  }
}
