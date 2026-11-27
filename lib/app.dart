import 'package:ceg_suivi/core/app_theme.dart';
import 'package:ceg_suivi/core/constants.dart';
import 'package:ceg_suivi/screens/ecran_accueil.dart';
import 'package:ceg_suivi/screens/ecran_dossier_financement.dart';
import 'package:ceg_suivi/screens/ecran_plan_financement.dart';
import 'package:ceg_suivi/screens/ecran_depenses.dart';
import 'package:ceg_suivi/screens/ecran_tranches.dart';
import 'package:ceg_suivi/screens/ecran_tableau_bord.dart';
import 'package:ceg_suivi/screens/ecran_alertes.dart';
import 'package:ceg_suivi/screens/ecran_parametres.dart';
import 'package:ceg_suivi/screens/ecran_login.dart';
import 'package:ceg_suivi/screens/ecran_utilisateurs.dart';
import 'package:ceg_suivi/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Application principale CEG-Suivi avec AuthGate (style EcolePro).
class CEGSuiviApp extends StatelessWidget {
  const CEGSuiviApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.nomApplication,
      theme: AppTheme.theme,
      localizationsDelegates: const [],
      supportedLocales: const [Locale('fr', 'FR')],
      locale: const Locale('fr', 'FR'),
      home: const AuthGate(),
      routes: {
        '/login': (context) => const EcranLogin(),
        '/accueil': (context) => const EcranAccueil(),
        '/dossier_financement': (context) => const EcranDossierFinancement(),
        '/plan_financement': (context) => const EcranPlanFinancement(),
        '/tranches': (context) => const EcranTranches(),
        '/depenses': (context) => const EcranDepenses(),
        '/tableau_bord': (context) => const EcranTableauBord(),
        '/alertes': (context) => const EcranAlertes(),
        '/parametres': (context) => const EcranParametres(),
        '/utilisateurs': (context) => const EcranUtilisateurs(),
      },
    );
  }
}

/// Gate d'authentification : affiche EcranLogin si non connecté, HomeShell sinon.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (!auth.estConnecte) {
      return const EcranLogin();
    }
    return const HomeShell();
  }
}

/// Coquille principale avec BottomNavigationBar.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  final List<Widget> _screens = [
    const EcranAccueil(),
    const EcranTableauBord(),
    const EcranDossierFinancement(),
    const EcranPlanFinancement(),
    const EcranTranches(),
    const EcranDepenses(),
    const EcranAlertes(),
  ];

  final List<String> _titres = [
    'Accueil',
    'Tableau de bord',
    'Dossier financement',
    'Plan financement',
    'Tranches',
    'Dépenses',
    'Alertes',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titres[_index]),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthProvider>().deconnecter();
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _index,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Accueil'),
          NavigationDestination(icon: Icon(Icons.dashboard), label: 'Bord'),
          NavigationDestination(icon: Icon(Icons.folder), label: 'Dossier'),
          NavigationDestination(icon: Icon(Icons.account_balance_wallet), label: 'Plan'),
          NavigationDestination(icon: Icon(Icons.attach_money), label: 'Tranches'),
          NavigationDestination(icon: Icon(Icons.receipt), label: 'Dépenses'),
          NavigationDestination(icon: Icon(Icons.notifications), label: 'Alertes'),
        ],
      ),
    );
  }
}