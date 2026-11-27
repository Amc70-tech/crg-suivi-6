import 'package:flutter/material.dart';

/// Constantes de l'application CEG-Suivi (pas d'enums ici).
class AppConstants {
  static const String nomApplication = 'CEG-Suivi';
  static const String versionBaseDeDonnees = '5';
  static const int dbVersion = 5;
  static const String nomBaseDeDonnees = 'ceg_suivi.db';
  static const String deviseParDefaut = 'FCFA';
  static const String localeParDefaut = 'fr_FR';

  // --- Seuils CEG / Apport ---
  static const double ratioF1ApportMinimum = 0.10; // 10% apport minimum F1
  static const double ratioF2ApportMinimum = 0.15; // 15% apport minimum F2
  static const double plafondCegF1 = 0.50; // 50% du crédit bancaire
  static const double plafondCegF2 = 0.30; // 30% du crédit bancaire

  // --- Seuils seuils de contrôle ---
  static const double seuilAlerteBudget = 0.90; // 90% du budget consommé
  static const double seuilCritiqueBudget = 1.00; // 100% du budget consommé

  // --- Clés des règles de contrôle (H1-H8) ---
  static const String regleH1 = 'h1'; // Cohérence montant CEG / plafond fenêtre
  static const String regleH2 = 'h2'; // Apport minimum selon fenêtre
  static const String regleH3 = 'h3'; // Montant total cohérent
  static const String regleH4 = 'h4'; // Tranches cohérentes avec plan
  static const String regleH5 = 'h5'; // Décaissements cohérents avec tranches
  static const String regleH6 = 'h6'; // Dépenses cohérentes avec décaissements
  static const String regleH7 = 'h7'; // Justificatifs présents
  static const String regleH8 = 'h8'; // Cohérence dates
}

/// Clés des règles de contrôle H1-H8.
class ReglesControleCle {
  static const String h1 = 'h1';
  static const String h2 = 'h2';
  static const String h3 = 'h3';
  static const String h4 = 'h4';
  static const String h5 = 'h5';
  static const String h6 = 'h6';
  static const String h7 = 'h7';
  static const String h8 = 'h8';
}
