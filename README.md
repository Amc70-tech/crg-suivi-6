# CEG-Suivi — Gestion post-financement CEG/PACIPA (Niger)

Application **Flutter + SQLite** entièrement **hors ligne**, pour le suivi des sous-projets financés par le **Crédit IFP**, la **Subvention CEG** et l'**Apport propre**. Elle fonctionne sur **Windows (PC)** et **Android**, et se compile via le workflow GitHub Actions fourni.

> Version 1.0.0 — Montants en **FCFA**, règles de la **Fenêtre 1** et **Fenêtre 2** du CEG.

---

## 1. Fonctionnalités

### Phase 1 — Dossier de financement
- Convention (CEG, Crédit IFP, Apport propre), accord de crédit IFP.
- Plan de financement consolidé (coût total = apport + crédit + CEG).
- Tranches (IFP / CEG) avec suivi des versements et décaissements.

### Phase 2 — Plan de financement & dépenses
- **Ventilation par ligne budgétaire** (Matériel, Travaux, Intrants, Transport…) avec répartition par source (Apport, Crédit, CEG).
- **Contrôle des ratios CEG** : alerte si la fenêtre n'est plus respectée.
  - Fenêtre 1 : CEG ≤ 50 % du crédit, Apport ≥ 10 % du coût total.
  - Fenêtre 2 : CEG ≤ 30 % du crédit, Apport ≥ 30 % du coût total.
- **Saisie des dépenses réelles** (date, montant, ligne budgétaire, source, fournisseur).
- **Justificatifs** (factures/reçus) attachés à chaque dépense.
- **Tableau de bord prévu vs réalisé** avec code couleur (vert = dans le budget, rouge = dépassement).

### Phase 3 — Tranches & reporting
- Gestion des tranches IFP et CEG, décaissements, tableau de bord consolidé.

---

## 2. Démarrage rapide (sans Flutter sur le PC)

1. Créez un dépôt GitHub **vide**.
2. Décompressez le projet et double-cliquez sur **`ENVOYER_SUR_GITHUB.bat`**, puis collez l'URL du dépôt.
3. Dans GitHub → **Actions**, le workflow compile :
   - **CEGSuivi-Windows** : application Windows (ZIP) ;
   - **CEGSuivi-Android-APK** : APK Android.
4. Téléchargez l'artefact, décompressez-le et installez.

> Le workflow `.github/workflows/build.yml` et le `pubspec.yaml` sont **fournis tels quels** (compilation Android/Windows validée). Ne les modifiez pas.

---

## 3. Première configuration

1. **Projet** : créez le projet (filière, région, fenêtre CEG).
2. **Dossier de financement** : saisissez la convention (montants CEG / Crédit / Apport) et l'accord IFP.
3. **Plan de financement** : ventilez le coût par ligne budgétaire et source.
4. **Tranches** : planifiez les tranches IFP et CEG.
5. **Dépenses** : saisissez les dépenses réelles et joignez les justificatifs.
6. **Tableau de bord** : suivez le prévu vs réalisé.

---

## 4. Base de données

- SQLite local (offline), base `ceg_suivi.db`.
- Tables : `projets`, `conventions`, `accords_credit_ifp`, `plans_financement`, `lignes_budget`, `tranches`, `decaissements`, `depenses`, `documents` (justificatifs), `notifications`, `audit_logs`.
- Migration automatique de schéma (version 2).

---

## 5. Rôles et permissions (indicatif)

| Action | Admin / Directeur | Comptable | Agent de terrain |
|---|:---:|:---:|:---:|
| Projet / convention | ✅ | ✅ | ❌ |
| Plan de financement | ✅ | ✅ | ❌ |
| Tranches / décaissements | ✅ | ✅ | ❌ |
| Dépenses (saisie) | ✅ | ✅ | ✅ |
| Justificatifs | ✅ | ✅ | ✅ |
| Tableau de bord | ✅ | ✅ | ✅ |
| Paramètres | ✅ | ❌ | ❌ |

---

## 6. Dépannage

| Problème | Solution |
|---|---|
| Échec Gradle / compileSdk | Le workflow fourni force compileSdk 36 et désactive le lint ; vérifiez que `build.yml` n'a pas été modifié. |
| APK ne s'installe pas | Autoriser les sources inconnues sur le téléphone. |
| Échec de l'envoi Git | Relancer `ENVOYER_SUR_GITHUB.bat` et laisser Git Credential Manager ouvrir la page de connexion. |
| « Chemin de surveillance déjà » | Bug Gradle VFS ; relancer le workflow. |

---

## 7. Licence & contact

Projet interne PACIPA / CEG — Niger. Support : voir les issues du dépôt GitHub.