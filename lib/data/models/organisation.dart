/// Modèle Organisation (CEG / PACIPA).
import 'package:ceg_suivi/core/database.dart';

class Organisation {
  final int? id;
  final String nom;
  final String sigle;
  final String? adresse;
  final String? telephone;
  final String? email;
  final String? logoPath;
  final bool actif;
  final DateTime? dateCreation;

  Organisation({
    this.id,
    required this.nom,
    required this.sigle,
    this.adresse,
    this.telephone,
    this.email,
    this.logoPath,
    this.actif = true,
    this.dateCreation,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'sigle': sigle,
      'adresse': adresse,
      'telephone': telephone,
      'email': email,
      'logo_path': logoPath,
      'actif': actif ? 1 : 0,
      'date_creation': dateCreation?.toIso8601String(),
    };
  }

  factory Organisation.fromMap(Map<String, dynamic> map) {
    return Organisation(
      id: map['id'] as int?,
      nom: map['nom'] as String? ?? '',
      sigle: map['sigle'] as String? ?? '',
      adresse: map['adresse'] as String?,
      telephone: map['telephone'] as String?,
      email: map['email'] as String?,
      logoPath: map['logo_path'] as String?,
      actif: (map['actif'] as int? ?? 1) == 1,
      dateCreation: map['date_creation'] != null
          ? DateTime.tryParse(map['date_creation'] as String)
          : null,
    );
  }
}
