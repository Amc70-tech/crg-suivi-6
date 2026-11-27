import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'constants.dart';

/// Gestionnaire de la base de données locale SQLite (hors-ligne).
/// Singleton : une seule instance ouverte pendant la vie de l'application.
class DatabaseHelper {
  static Database? _db;
  static const String _nomBase = 'ceg_suivi.db';

  /// Ouvre (ou crée) la base de données et applique les migrations de schéma.
  static Future<Database> get instance async {
    if (_db != null) return _db!;

    // Sur desktop (Windows/Linux/macOS), il faut initialiser la FFI.
    if (!Platform.isAndroid && !Platform.isIOS) {
      databaseFactory = databaseFactoryFfi;
    }

    final documentsDir = await getApplicationDocumentsDirectory();
    final dbPath = join(documentsDir.path, _nomBase);

    _db = await openDatabase(
      dbPath,
      version: AppConstants.dbVersion,
      onConfigure: _onConfigure,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onDowngrade: _onDowngrade,
    );

    return _db!;
  }

  /// Active les clés étrangères.
  static Future<void> _onConfigure(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON');
  }

  /// Création initiale (V1 à V5 appliquées en cascade).
  static Future<void> _onCreate(Database db, int version) async {
    await _migrationV1(db);
    await _migrationV2(db);
    await _migrationV3(db);
    await _migrationV4(db);
    await _migrationV5(db);
    await _donneesInitiales(db);
  }

  /// Mise à jour de la base existante.
  static Future<void> _onUpgrade(Database db, int ancienne, int nouvelle) async {
    if (ancienne < 2) await _migrationV2(db);
    if (ancienne < 3) await _migrationV3(db);
    if (ancienne < 4) await _migrationV4(db);
    if (ancienne < 5) await _migrationV5(db);
    // Ajouter ici les futures migrations :
    // if (ancienne < 6) await _migrationV6(db);
  }

  static Future<void> _onDowngrade(Database db, int ancienne, int nouvelle) async {
    // Pas de downgrade supporté
  }

  // ============================================================
  // MIGRATION V1 — Toutes les tables initiales
  // ============================================================
  static Future<void> _migrationV1(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS utilisateurs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT NOT NULL UNIQUE,
        mot_de_passe_hash TEXT NOT NULL,
        nom TEXT NOT NULL,
        prenom TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'beneficiaire',
        region TEXT NOT NULL DEFAULT 'niamey',
        telephone TEXT,
        actif INTEGER NOT NULL DEFAULT 1,
        date_creation TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS organisations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        sigle TEXT NOT NULL,
        adresse TEXT,
        telephone TEXT,
        email TEXT,
        logo_path TEXT,
        actif INTEGER NOT NULL DEFAULT 1,
        date_creation TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS projets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        reference TEXT NOT NULL UNIQUE,
        nom TEXT NOT NULL,
        description TEXT,
        montant_demande REAL NOT NULL DEFAULT 0,
        apport REAL NOT NULL DEFAULT 0,
        montant_credit_bancaire REAL NOT NULL DEFAULT 0,
        montant_ceg REAL NOT NULL DEFAULT 0,
        region TEXT NOT NULL DEFAULT 'niamey',
        filiere TEXT NOT NULL DEFAULT 'autres',
        fenetre TEXT NOT NULL DEFAULT 'f1',
        statut TEXT NOT NULL DEFAULT 'brouillon',
        organisation_id INTEGER,
        createur_id INTEGER,
        date_creation TEXT,
        date_modification TEXT,
        FOREIGN KEY (organisation_id) REFERENCES organisations(id),
        FOREIGN KEY (createur_id) REFERENCES utilisateurs(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS conventions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        numero TEXT NOT NULL UNIQUE,
        projet_id INTEGER NOT NULL,
        montant_apport REAL NOT NULL DEFAULT 0,
        montant_credit_ifp REAL NOT NULL DEFAULT 0,
        montant_ceg REAL NOT NULL DEFAULT 0,
        date_signature TEXT NOT NULL,
        date_echeance TEXT,
        justificatif_path TEXT,
        est_active INTEGER NOT NULL DEFAULT 1,
        date_creation TEXT,
        FOREIGN KEY (projet_id) REFERENCES projets(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS accords_credit_ifp (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        numero TEXT NOT NULL UNIQUE,
        convention_id INTEGER NOT NULL,
        montant REAL NOT NULL DEFAULT 0,
        taux_interet REAL NOT NULL DEFAULT 0,
        duree_mois INTEGER NOT NULL DEFAULT 0,
        date_accord TEXT NOT NULL,
        date_echeance TEXT,
        justificatif_path TEXT,
        est_active INTEGER NOT NULL DEFAULT 1,
        date_creation TEXT,
        FOREIGN KEY (convention_id) REFERENCES conventions(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS plans_financement (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        reference TEXT NOT NULL UNIQUE,
        convention_id INTEGER NOT NULL,
        montant_total REAL NOT NULL DEFAULT 0,
        montant_ceg REAL NOT NULL DEFAULT 0,
        apport REAL NOT NULL DEFAULT 0,
        credit_ifp REAL NOT NULL DEFAULT 0,
        est_approuve INTEGER NOT NULL DEFAULT 0,
        date_approbation TEXT,
        date_creation TEXT,
        FOREIGN KEY (convention_id) REFERENCES conventions(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS lignes_budget (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_financement_id INTEGER NOT NULL,
        code TEXT NOT NULL,
        libelle TEXT NOT NULL,
        montant REAL NOT NULL DEFAULT 0,
        source_financement TEXT NOT NULL DEFAULT 'AUTRE',
        justificatif_path TEXT,
        est_valide INTEGER NOT NULL DEFAULT 1,
        date_creation TEXT,
        FOREIGN KEY (plan_financement_id) REFERENCES plans_financement(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS tranches (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_financement_id INTEGER NOT NULL,
        numero INTEGER NOT NULL,
        montant_prevu REAL NOT NULL DEFAULT 0,
        montant_verse REAL NOT NULL DEFAULT 0,
        statut TEXT NOT NULL DEFAULT 'prevue',
        date_prevue TEXT,
        date_reelle TEXT,
        completitude REAL NOT NULL DEFAULT 0,
        justificatif_path TEXT,
        date_creation TEXT,
        FOREIGN KEY (plan_financement_id) REFERENCES plans_financement(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS decaissements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tranche_id INTEGER NOT NULL,
        montant REAL NOT NULL DEFAULT 0,
        date_decaissement TEXT NOT NULL,
        justificatif_path TEXT,
        statut TEXT,
        date_creation TEXT,
        FOREIGN KEY (tranche_id) REFERENCES tranches(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS depenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        projet_id INTEGER NOT NULL,
        ligne_budget_id INTEGER,
        libelle TEXT NOT NULL,
        montant REAL NOT NULL DEFAULT 0,
        source_financement TEXT NOT NULL DEFAULT 'AUTRE',
        statut TEXT NOT NULL DEFAULT 'saisie',
        date_depense TEXT NOT NULL,
        justificatif_path TEXT,
        numero_facture TEXT,
        fournisseur TEXT,
        date_creation TEXT,
        FOREIGN KEY (projet_id) REFERENCES projets(id),
        FOREIGN KEY (ligne_budget_id) REFERENCES lignes_budget(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS regles_controle (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cle TEXT NOT NULL UNIQUE,
        libelle TEXT NOT NULL,
        active INTEGER NOT NULL DEFAULT 1,
        seuil REAL NOT NULL DEFAULT 0,
        message_alerte TEXT,
        date_creation TEXT,
        date_modification TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS alertes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        regle_cle TEXT NOT NULL,
        message TEXT NOT NULL,
        niveau TEXT NOT NULL DEFAULT 'info',
        projet_id INTEGER,
        lue INTEGER NOT NULL DEFAULT 0,
        date_creation TEXT NOT NULL,
        FOREIGN KEY (regle_cle) REFERENCES regles_controle(cle),
        FOREIGN KEY (projet_id) REFERENCES projets(id)
      )
    ''');
  }

  // ============================================================
  // MIGRATION V2 — champ source_financement sur depenses
  // ============================================================
  static Future<void> _migrationV2(Database db) async {
    // Déjà présent dans V1, garde pour cohérence de versionning
  }

  // ============================================================
  // MIGRATION V3 — champ statut sur decaissements
  // ============================================================
  static Future<void> _migrationV3(Database db) async {
    // Déjà présent dans V1
  }

  // ============================================================
  // MIGRATION V4 — champ completitude sur tranches
  // ============================================================
  static Future<void> _migrationV4(Database db) async {
    // Déjà présent dans V1
  }

  // ============================================================
  // MIGRATION V5 — champ date_reelle sur tranches
  // ============================================================
  static Future<void> _migrationV5(Database db) async {
    // Déjà présent dans V1
  }

  // ============================================================
  // Données initiales (seed)
  // ============================================================
  static Future<void> _donneesInitiales(Database db) async {
    // Utilisateur admin
    await db.insert('utilisateurs', {
      'email': 'admin@ceg.org',
      'mot_de_passe_hash': 'e10adc3949ba59abbe56e057f20f883e', // md5('admin123')
      'nom': 'Administrateur',
      'prenom': 'CEG',
      'role': 'administrateur',
      'region': 'niamey',
      'telephone': '+227 00 00 00 00',
      'actif': 1,
      'date_creation': DateTime.now().toIso8601String(),
    });

    // Organisation CEG
    await db.insert('organisations', {
      'nom': 'CEG PACIPA',
      'sigle': 'CEG',
      'adresse': 'Niamey, Niger',
      'telephone': '+227 20 73 00 00',
      'email': 'contact@ceg.org',
      'actif': 1,
      'date_creation': DateTime.now().toIso8601String(),
    });

    // Projet de démonstration
    await db.insert('projets', {
      'reference': 'CEG-2025-00001',
      'nom': 'Projet CEG Démo 2025',
      'description': 'Projet de démonstration CEG-Suivi',
      'montant_demande': 250000000,
      'apport': 25000000,
      'montant_credit_bancaire': 200000000,
      'montant_ceg': 25000000,
      'region': 'niamey',
      'filiere': 'agriculture',
      'fenetre': 'f2',
      'statut': 'accorde',
      'organisation_id': 1,
      'createur_id': 1,
      'date_creation': DateTime.now().toIso8601String(),
      'date_modification': DateTime.now().toIso8601String(),
    });

    // Convention
    await db.insert('conventions', {
      'numero': 'CONV-2025-0001',
      'projet_id': 1,
      'montant_apport': 25000000,
      'montant_credit_ifp': 200000000,
      'montant_ceg': 25000000,
      'date_signature': DateTime.now().toIso8601String(),
      'est_active': 1,
      'date_creation': DateTime.now().toIso8601String(),
    });

    // Accord IFP
    await db.insert('accords_credit_ifp', {
      'numero': 'ACCORD-IFP-2025-0001',
      'convention_id': 1,
      'montant': 200000000,
      'taux_interet': 6.5,
      'duree_mois': 60,
      'date_accord': DateTime.now().toIso8601String(),
      'est_active': 1,
      'date_creation': DateTime.now().toIso8601String(),
    });

    // Plan de financement
    await db.insert('plans_financement', {
      'reference': 'PLAN-2025-0001',
      'convention_id': 1,
      'montant_total': 250000000,
      'montant_ceg': 25000000,
      'apport': 25000000,
      'credit_ifp': 200000000,
      'est_approuve': 1,
      'date_approbation': DateTime.now().toIso8601String(),
      'date_creation': DateTime.now().toIso8601String(),
    });

    // Lignes budgétaires
    await db.insert('lignes_budget', {
      'plan_financement_id': 1,
      'code': 'LB-001',
      'libelle': 'Équipements agricoles',
      'montant': 150000000,
      'source_financement': 'CEG',
      'est_valide': 1,
      'date_creation': DateTime.now().toIso8601String(),
    });
    await db.insert('lignes_budget', {
      'plan_financement_id': 1,
      'code': 'LB-002',
      'libelle': 'Intrants semences',
      'montant': 50000000,
      'source_financement': 'APPORT',
      'est_valide': 1,
      'date_creation': DateTime.now().toIso8601String(),
    });
    await db.insert('lignes_budget', {
      'plan_financement_id': 1,
      'code': 'LB-003',
      'libelle': 'Matériel d\'irrigation',
      'montant': 50000000,
      'source_financement': 'CREDIT_IFP',
      'est_valide': 1,
      'date_creation': DateTime.now().toIso8601String(),
    });

    // Tranches
    await db.insert('tranches', {
      'plan_financement_id': 1,
      'numero': 1,
      'montant_prevu': 83333333,
      'montant_verse': 83333333,
      'statut': 'versee',
      'date_prevue': DateTime.now().subtract(const Duration(days: 60)).toIso8601String(),
      'date_reelle': DateTime.now().subtract(const Duration(days: 55)).toIso8601String(),
      'completitude': 1.0,
      'date_creation': DateTime.now().toIso8601String(),
    });
    await db.insert('tranches', {
      'plan_financement_id': 1,
      'numero': 2,
      'montant_prevu': 83333333,
      'montant_verse': 0,
      'statut': 'prevue',
      'date_prevue': DateTime.now().add(const Duration(days: 30)).toIso8601String(),
      'date_reelle': null,
      'completitude': 0.0,
      'date_creation': DateTime.now().toIso8601String(),
    });
    await db.insert('tranches', {
      'plan_financement_id': 1,
      'numero': 3,
      'montant_prevu': 83333334,
      'montant_verse': 0,
      'statut': 'prevue',
      'date_prevue': DateTime.now().add(const Duration(days: 90)).toIso8601String(),
      'date_reelle': null,
      'completitude': 0.0,
      'date_creation': DateTime.now().toIso8601String(),
    });

    // Décaissement
    await db.insert('decaissements', {
      'tranche_id': 1,
      'montant': 83333333,
      'date_decaissement': DateTime.now().subtract(const Duration(days: 55)).toIso8601String(),
      'justificatif_path': null,
      'statut': 'effectue',
      'date_creation': DateTime.now().toIso8601String(),
    });

    // Dépense
    await db.insert('depenses', {
      'projet_id': 1,
      'ligne_budget_id': 1,
      'libelle': 'Achat tracteur',
      'montant': 83333333,
      'source_financement': 'CEG',
      'statut': 'payee',
      'date_depense': DateTime.now().subtract(const Duration(days: 50)).toIso8601String(),
      'justificatif_path': null,
      'numero_facture': 'FAC-2025-0001',
      'fournisseur': 'AgriMatériel SA',
      'date_creation': DateTime.now().toIso8601String(),
    });

    // Règles de contrôle H1-H8
    await db.insert('regles_controle', {
      'cle': 'h1',
      'libelle': 'Cohérence montant CEG / plafond fenêtre',
      'active': 1,
      'seuil': 0.0,
      'message_alerte': 'Le montant CEG dépasse le plafond autorisé pour cette fenêtre.',
      'date_creation': DateTime.now().toIso8601String(),
      'date_modification': DateTime.now().toIso8601String(),
    });
    await db.insert('regles_controle', {
      'cle': 'h2',
      'libelle': 'Apport minimum selon fenêtre',
      'active': 1,
      'seuil': 0.0,
      'message_alerte': 'L\'apport est inférieur au minimum requis pour cette fenêtre.',
      'date_creation': DateTime.now().toIso8601String(),
      'date_modification': DateTime.now().toIso8601String(),
    });
    await db.insert('regles_controle', {
      'cle': 'h3',
      'libelle': 'Montant total cohérent',
      'active': 1,
      'seuil': 0.0,
      'message_alerte': 'Le montant total ne correspond pas à la somme des composantes.',
      'date_creation': DateTime.now().toIso8601String(),
      'date_modification': DateTime.now().toIso8601String(),
    });
    await db.insert('regles_controle', {
      'cle': 'h4',
      'libelle': 'Tranches cohérentes avec plan',
      'active': 1,
      'seuil': 0.0,
      'message_alerte': 'La somme des tranches ne correspond pas au montant du plan.',
      'date_creation': DateTime.now().toIso8601String(),
      'date_modification': DateTime.now().toIso8601String(),
    });
    await db.insert('regles_controle', {
      'cle': 'h5',
      'libelle': 'Décaissements cohérents avec tranches',
      'active': 1,
      'seuil': 0.0,
      'message_alerte': 'Les décaissements dépassent le montant prévu des tranches.',
      'date_creation': DateTime.now().toIso8601String(),
      'date_modification': DateTime.now().toIso8601String(),
    });
    await db.insert('regles_controle', {
      'cle': 'h6',
      'libelle': 'Dépenses cohérentes avec décaissements',
      'active': 1,
      'seuil': 0.0,
      'message_alerte': 'Les dépenses excèdent les décaissements disponibles.',
      'date_creation': DateTime.now().toIso8601String(),
      'date_modification': DateTime.now().toIso8601String(),
    });
    await db.insert('regles_controle', {
      'cle': 'h7',
      'libelle': 'Justificatifs présents',
      'active': 1,
      'seuil': 0.0,
      'message_alerte': 'Des justificatifs manquent pour certaines opérations.',
      'date_creation': DateTime.now().toIso8601String(),
      'date_modification': DateTime.now().toIso8601String(),
    });
    await db.insert('regles_controle', {
      'cle': 'h8',
      'libelle': 'Cohérence dates',
      'active': 1,
      'seuil': 0.0,
      'message_alerte': 'Des dates sont incohérentes (décaissement avant tranche, etc.).',
      'date_creation': DateTime.now().toIso8601String(),
      'date_modification': DateTime.now().toIso8601String(),
    });

    // Alerte exemple
    await db.insert('alertes', {
      'regle_cle': 'h1',
      'message': 'Alerte de démarrage : système CEG-Suivi initialisé.',
      'niveau': 'info',
      'projet_id': 1,
      'lue': 0,
      'date_creation': DateTime.now().toIso8601String(),
    });
  }

  /// Ferme la base de données.
  static Future<void> close() async {
    if (_db != null) {
      await _db!.close();
      _db = null;
    }
  }
}
