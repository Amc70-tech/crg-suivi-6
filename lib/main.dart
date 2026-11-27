import 'package:ceg_suivi/app.dart';
import 'package:ceg_suivi/core/services/formatters.dart';
import 'package:ceg_suivi/providers/alertes_provider.dart';
import 'package:ceg_suivi/providers/auth_provider.dart';
import 'package:ceg_suivi/providers/depense_provider.dart';
import 'package:ceg_suivi/providers/financement_provider.dart';
import 'package:ceg_suivi/providers/lignes_budget_provider.dart';
import 'package:ceg_suivi/providers/projet_provider.dart';
import 'package:ceg_suivi/providers/tranches_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialisation FFI pour desktop (Windows)
  if (!Platform.isAndroid && !Platform.isIOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  // Locale française
  Formatters.initialiser();
  await initializeDateFormatting('fr_FR', null);

  final auth = AuthProvider();
  await auth.initialiser();

  final projet = ProjetProvider();
  final financement = FinancementProvider();
  financement.lierProjetProvider(projet);

  final tranches = TranchesProvider(planFinancementId: 1);
  final lignes = LignesBudgetProvider(planFinancementId: 1);
  final depenses = DepenseProvider(projetId: 1);
  final alertes = AlertesProvider();

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: auth),
        Provider.value(value: projet),
        Provider.value(value: financement),
        Provider.value(value: tranches),
        Provider.value(value: lignes),
        Provider.value(value: depenses),
        Provider.value(value: alertes),
      ],
      child: const CEGSuiviApp(),
    ),
  );
}
