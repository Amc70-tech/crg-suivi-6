/// Modèle Utilisateur et énumérations de référence (source de vérité).
import 'package:ceg_suivi/core/database.dart';

/// Rôles utilisateurs de l'application CEG-Suivi.
enum RoleUtilisateur { beneficiaire, agent_ceg, agent_ifp, administrateur }

extension RoleUtilisateurExtension on RoleUtilisateur {
  String get libelle {
    switch (this) {
      case RoleUtilisateur.beneficiaire:
        return 'Bénéficiaire promoteur';
      case RoleUtilisateur.agent_ceg:
        return 'Agent PACIPA / CEG';
      case RoleUtilisateur.agent_ifp:
        return 'Agent IFP';
      case RoleUtilisateur.administrateur:
        return 'Administrateur';
    }
  }

  static RoleUtilisateur fromString(String s) {
    switch (s) {
      case 'agent_ceg':
        return RoleUtilisateur.agent_ceg;
      case 'agent_ifp':
        return RoleUtilisateur.agent_ifp;
      case 'administrateur':
        return RoleUtilisateur.administrateur;
      default:
        return RoleUtilisateur.beneficiaire;
    }
  }
}

/// Régions éligibles au mécanisme CEG/PACIPA.
enum Region { agadez, diffa, dosso, maradi, tahoua, tillaberi, niamey, zinder }

extension RegionExtension on Region {
  String get libelle {
    switch (this) {
      case Region.agadez:
        return 'Agadez';
      case Region.diffa:
        return 'Diffa';
      case Region.dosso:
        return 'Dosso';
      case Region.maradi:
        return 'Maradi';
      case Region.tahoua:
        return 'Tahoua';
      case Region.tillaberi:
        return 'Tillabéri';
      case Region.niamey:
        return 'Niamey';
      case Region.zinder:
        return 'Zinder';
    }
  }

  static Region fromString(String s) {
    switch (s) {
      case 'Agadez':
        return Region.agadez;
      case 'Diffa':
        return Region.diffa;
      case 'Dosso':
        return Region.dosso;
      case 'Maradi':
        return Region.maradi;
      case 'Tahoua':
        return Region.tahoua;
      case 'Tillabéri':
        return Region.tillaberi;
      case 'Niamey':
        return Region.niamey;
      case 'Zinder':
        return Region.zinder;
      default:
        return Region.niamey;
    }
  }
}

/// Fenêtre de financement CEG.
enum Fenetre { f1, f2 }

extension FenetreExtension on Fenetre {
  String get libelle {
    switch (this) {
      case Fenetre.f1:
        return 'Fenêtre 1 (15 à <120 millions FCFA)';
      case Fenetre.f2:
        return 'Fenêtre 2 (120 à 300 millions FCFA)';
    }
  }

  /// Plafond CEG en pourcentage du crédit bancaire selon la fenêtre.
  double get plafondCeGPourcentageDuCredit {
    switch (this) {
      case Fenetre.f1:
        return 50.0;
      case Fenetre.f2:
        return 30.0;
    }
  }

  static Fenetre fromString(String s) {
    switch (s.toLowerCase()) {
      case 'f1':
        return Fenetre.f1;
      case 'f2':
        return Fenetre.f2;
      default:
        return Fenetre.f1;
    }
  }
}

/// Filières de projet.
enum Filiere { agriculture, elevage, peche, commerce, artisanat, industrie, autres }

extension FiliereExtension on Filiere {
  String get libelle {
    switch (this) {
      case Filiere.agriculture:
        return 'Agriculture';
      case Filiere.elevage:
        return 'Élevage';
      case Filiere.peche:
        return 'Pêche';
      case Filiere.commerce:
        return 'Commerce';
      case Filiere.artisanat:
        return 'Artisanat';
      case Filiere.industrie:
        return 'Industrie';
      case Filiere.autres:
        return 'Autres';
    }
  }

  static Filiere fromString(String s) {
    switch (s.toLowerCase()) {
      case 'agriculture':
        return Filiere.agriculture;
      case 'elevage':
        return Filiere.elevage;
      case 'peche':
        return Filiere.peche;
      case 'commerce':
        return Filiere.commerce;
      case 'artisanat':
        return Filiere.artisanat;
      case 'industrie':
        return Filiere.industrie;
      default:
        return Filiere.autres;
    }
  }
}

/// Statuts de projet.
enum StatutProjet { brouillon, soumis, instruit, accorde, rejete, cloture, archive }

extension StatutProjetExtension on StatutProjet {
  String get libelle {
    switch (this) {
      case StatutProjet.brouillon:
        return 'Brouillon';
      case StatutProjet.soumis:
        return 'Soumis';
      case StatutProjet.instruit:
        return 'Instruit';
      case StatutProjet.accorde:
        return 'Accordé';
      case StatutProjet.rejete:
        return 'Rejeté';
      case StatutProjet.cloture:
        return 'Cloturé';
      case StatutProjet.archive:
        return 'Archivé';
    }
  }

  static StatutProjet fromString(String s) {
    switch (s.toLowerCase()) {
      case 'brouillon':
        return StatutProjet.brouillon;
      case 'soumis':
        return StatutProjet.soumis;
      case 'instruit':
        return StatutProjet.instruit;
      case 'accorde':
        return StatutProjet.accorde;
      case 'rejete':
        return StatutProjet.rejete;
      case 'cloture':
        return StatutProjet.cloture;
      case 'archive':
        return StatutProjet.archive;
      default:
        return StatutProjet.brouillon;
    }
  }
}

/// Modèle Utilisateur.
class Utilisateur {
  final int? id;
  final String email;
  final String motDePasseHash;
  final String nom;
  final String prenom;
  final RoleUtilisateur role;
  final Region region;
  final String? telephone;
  final bool actif;
  final DateTime? dateCreation;

  Utilisateur({
    this.id,
    required this.email,
    required this.motDePasseHash,
    required this.nom,
    required this.prenom,
    required this.role,
    required this.region,
    this.telephone,
    this.actif = true,
    this.dateCreation,
  });

  String get nomComplet => '$prenom $nom';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'mot_de_passe_hash': motDePasseHash,
      'nom': nom,
      'prenom': prenom,
      'role': role.toString().split('.').last,
      'region': region.toString().split('.').last,
      'telephone': telephone,
      'actif': actif ? 1 : 0,
      'date_creation': dateCreation?.toIso8601String(),
    };
  }

  factory Utilisateur.fromMap(Map<String, dynamic> map) {
    return Utilisateur(
      id: map['id'] as int?,
      email: map['email'] as String? ?? '',
      motDePasseHash: map['mot_de_passe_hash'] as String? ?? '',
      nom: map['nom'] as String? ?? '',
      prenom: map['prenom'] as String? ?? '',
      role: roleUtilisateurFromString(map['role'] as String? ?? 'beneficiaire'),
      region: regionFromString(map['region'] as String? ?? 'niamey'),
      telephone: map['telephone'] as String?,
      actif: (map['actif'] as int? ?? 1) == 1,
      dateCreation: map['date_creation'] != null
          ? DateTime.tryParse(map['date_creation'] as String)
          : null,
    );
  }
}

// Fonctions top-level de conversion (contournent la limitation enum < Dart 3.5).
Region regionFromString(String s) {
  switch (s.toLowerCase()) {
    case 'agadez': return Region.agadez;
    case 'diffa': return Region.diffa;
    case 'dosso': return Region.dosso;
    case 'maradi': return Region.maradi;
    case 'tahoua': return Region.tahoua;
    case 'tillaberi': return Region.tillaberi;
    case 'zinder': return Region.zinder;
    default: return Region.niamey;
  }
}

Filiere filiereFromString(String s) {
  switch (s.toLowerCase()) {
    case 'agriculture': return Filiere.agriculture;
    case 'elevage': return Filiere.elevage;
    case 'peche': return Filiere.peche;
    case 'commerce': return Filiere.commerce;
    case 'artisanat': return Filiere.artisanat;
    case 'industrie': return Filiere.industrie;
    default: return Filiere.autres;
  }
}

Fenetre fenetreFromString(String s) {
  switch (s.toLowerCase()) {
    case 'f2': return Fenetre.f2;
    default: return Fenetre.f1;
  }
}

StatutProjet statutProjetFromString(String s) {
  switch (s.toLowerCase()) {
    case 'soumis': return StatutProjet.soumis;
    case 'instruit': return StatutProjet.instruit;
    case 'accorde': return StatutProjet.accorde;
    case 'rejete': return StatutProjet.rejete;
    case 'cloture': return StatutProjet.cloture;
    case 'archive': return StatutProjet.archive;
    default: return StatutProjet.brouillon;
  }
}

RoleUtilisateur roleUtilisateurFromString(String s) {
  switch (s.toLowerCase()) {
    case 'agent_ceg': return RoleUtilisateur.agent_ceg;
    case 'agent_ifp': return RoleUtilisateur.agent_ifp;
    case 'administrateur': return RoleUtilisateur.administrateur;
    default: return RoleUtilisateur.beneficiaire;
  }
}
