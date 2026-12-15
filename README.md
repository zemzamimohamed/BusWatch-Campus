# BusWatch Campus — Suivi Collaboratif des Bus Universitaires (Nador)

**Année Universitaire :** 2025/2026

**Professeur encadrant :** RABHI Ouzayr

**Réalisé par :**
- Zemzami Mohamed
- Adarraz Abdellah
- Al Yarrudi Moustafa

Application mobile **Flutter & Dart** réalisée dans le cadre du module **Développement Mobile** (Filière ILCS, Semestre 3, École Supérieure de Technologie de Nador).

**BusWatch Campus** permet aux étudiants de consulter les lignes de bus desservant les campus de Nador, de connaître le dernier arrêt signalé, l'état du bus, son niveau d'affluence et l'heure d'arrivée estimée (**ETA**) aux arrêts suivants, grâce aux signalements collaboratifs enregistrés localement dans **SQLite**.

> **Périmètre retenu : Groupe de 3 étudiants (Socle de base SQLite)**  
> Conformément au cahier des charges pour un groupe de 3 étudiants, l'application repose exclusivement sur une base locale **SQLite** hors-ligne (sans Firebase, sans authentification, sans système de votes et sans écran de statistiques).  
> **Avertissement :** Les 4 lignes, arrêts et durées inter-arrêts de Nador intégrés sont des **données de démonstration** à but académique et ne constituent pas des horaires officiels.

---

## Fonctionnalités principales

- **Base locale SQLite (`sqflite` + `path`)** :
  - 3 tables relationnelles : `bus_lines`, `bus_stops`, `reports`.
  - Peuplement automatique au démarrage (`DemoSeeder`) avec **4 lignes de démonstration** à Nador (`L12`, `L04`, `L08`, `L15`), comportant **5 à 7 arrêts ordonnés** chacune (`Gare Routière`, `Centre-Ville`, `Bibliothèque`, `Cité Universitaire`, `Faculté des Sciences`, `EST Nador`, `Corniche Nador`, `Hay Al Matar`, `Al Aaroui`, etc.).
- **Écran d'accueil (`HomeScreen`)** :
  - Barre de recherche instantanée par **code/nom de ligne** ou par **nom d'arrêt**.
  - Cartes des lignes affichant le dernier signalement, le niveau d'affluence et le prochain ETA.
  - Fil chronologique des **derniers signalements** avec filtre par ligne.
- **Écran détail de ligne (`LineDetailScreen`)** :
  - Résumé du dernier bus signalé (arrêt, heure, état, affluence) et du prochain arrêt estimé.
  - Chronologie visuelle des arrêts (`Déjà passé`, `Dernière position signalée`, `ETA HH:mm`, ou `Perturbé` en cas de panne).
- **Calcul automatique d'ETA (`EtaCalculator`)** :
  - Additionne les durées inter-arrêts (`mins_from_prev`) à partir de l'heure du dernier signalement pour estimer le passage aux arrêts suivants au format `HH:mm`.
  - Suspend le calcul d'ETA vers les arrêts suivants lorsqu'un bus est signalé `EN PANNE`.
- **Formulaire de signalement rapide (`AddReportScreen`)** :
  - 4 sélections rapides : **ligne**, **arrêt**, **état** (`PASSAGE`, `COMPLET`, `RETARD`, `PANNE`) et **niveau d'affluence** (`1 : Faible`, `2 : Moyenne`, `3 : Élevée`).
  - **Protection anti-spam (2 minutes)** : bloque tout nouveau signalement sur la même ligne pendant 120 secondes après le dernier signalement, avec compte à rebours en direct.

---

## Architecture du dossier `lib/`

```text
lib/
├── main.dart                         # Point d'entrée et thème Bleu & Blanc
├── theme/
│   └── app_theme.dart                # Palette Material 3 (Bleu & Blanc)
├── models/
│   ├── bus_line.dart                 # Modèle BusLine (toMap / fromMap)
│   ├── bus_stop.dart                 # Modèle BusStop (toMap / fromMap)
│   └── report.dart                   # Modèle Report, BusStatus & ReportDetail
├── data/
│   ├── db_helper.dart                # Initialisation et schéma SQLite (3 tables)
│   ├── demo_seeder.dart              # Jeu de données de démonstration Nador
│   └── bus_repository.dart           # Requêtes SQLite, recherche et anti-spam
├── services/
│   ├── eta_calculator.dart           # Algorithme de calcul ETA et formatage HH:mm
│   └── anti_spam_service.dart        # Garde-fou anti-spam de 2 minutes par ligne
├── screens/
│   ├── home_screen.dart              # Accueil, recherche et fil des signalements
│   ├── line_detail_screen.dart       # Détail d'une ligne et chronologie des arrêts
│   └── add_report_screen.dart        # Formulaire rapide de signalement
└── widgets/
    ├── bus_line_card.dart            # Carte de ligne de bus
    ├── report_card.dart              # Carte de signalement
    ├── stop_timeline_tile.dart       # Nœud de chronologie d'arrêt + ETA
    ├── status_badge.dart             # Badge d'état (PASSAGE, COMPLET, RETARD, PANNE)
    └── crowd_indicator.dart          # Indicateur visuel d'affluence (1–3)
```

---

## Packages utilisés

| Package | Rôle dans l'application |
| :--- | :--- |
| `sqflite` | Base de données locale SQLite (création des tables, requêtes et persistance hors-ligne) |
| `path` | Construction sécurisée du chemin du fichier de base de données |
| `intl` | Formatage des heures `HH:mm` pour l'affichage des ETA et signalements |
| `material_ui` | Composants Material 3 de l'interface utilisateur |
| `sqflite_common_ffi` *(dev)* | Exécution des tests SQLite en mémoire sur poste de développement |

---

## Répartition des membres (Groupe de 3 étudiants)

| Étudiant | Rôle principal | Réalisations |
| :--- | :--- | :--- |
| **Étudiant 1** | Base de données & Architecture | Schéma SQLite (`db_helper.dart`), modèles (`bus_line.dart`, `bus_stop.dart`, `report.dart`), jeu de données Nador (`demo_seeder.dart`) et dépôt (`bus_repository.dart`). |
| **Étudiant 2** | Logique métier & Qualité | Algorithme ETA (`eta_calculator.dart`), garde-fou anti-spam 2 minutes (`anti_spam_service.dart`), tests unitaires et tests d'intégration SQLite. |
| **Étudiant 3** | Interface Utilisateur & Livrables | Charte Bleu & Blanc (`app_theme.dart`), écrans (`home_screen.dart`, `line_detail_screen.dart`, `add_report_screen.dart`), widgets réutilisables, documentation et build APK. |

---

## Étapes pour lancer l'application

1. **Vérifier l'environnement Flutter** :
   ```bash
   flutter doctor
   ```
2. **Installer les dépendances** :
   ```bash
   flutter pub get
   ```
3. **Analyser et exécuter les tests** :
   ```bash
   flutter analyze
   flutter test
   ```
4. **Lancer l'application sur un émulateur ou appareil Android** :
   ```bash
   flutter run
   ```
5. **Générer l'APK Release** :
   ```bash
   flutter build apk --release
   ```
   L'exécutable généré se trouve dans `build/app/outputs/flutter-apk/app-release.apk`.
