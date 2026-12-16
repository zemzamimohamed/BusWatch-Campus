<div align="center">

<img src="assets/banner.svg" alt="BusWatch Campus — Suivi collaboratif des bus universitaires de Nador" width="100%"/>

<br/>

<img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter"/>
<img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart"/>
<img src="https://img.shields.io/badge/SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white" alt="SQLite"/>
<img src="https://img.shields.io/badge/Material_3-1565C0?style=for-the-badge&logo=materialdesign&logoColor=white" alt="Material 3"/>
<img src="https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android"/>

<img src="https://img.shields.io/badge/Mode-Hors--ligne-0D47A1?style=flat-square&logo=wifi&logoColor=white" alt="Hors-ligne"/>
<img src="https://img.shields.io/badge/Lignes_de_d%C3%A9mo-4-1E88E5?style=flat-square&logo=googlemaps&logoColor=white" alt="4 lignes de démo"/>
<img src="https://img.shields.io/badge/Tables_SQLite-3-1565C0?style=flat-square&logo=sqlite&logoColor=white" alt="3 tables SQLite"/>
<img src="https://img.shields.io/badge/Anti--spam-2_min-FFC107?style=flat-square&logoColor=black" alt="Anti-spam 2 minutes"/>
<img src="https://img.shields.io/badge/Ann%C3%A9e-2025%2F2026-0D47A1?style=flat-square&logo=googlescholar&logoColor=white" alt="Année 2025/2026"/>
<img src="https://img.shields.io/badge/Projet-Acad%C3%A9mique-FFC107?style=flat-square&logo=academia&logoColor=black" alt="Projet académique"/>

<br/><br/>

**🚏 Consultez les lignes · 📍 Repérez le dernier arrêt signalé · 🕒 Anticipez l'heure d'arrivée (ETA)**

<br/>

[📖 À propos](#about) &nbsp;•&nbsp;
[✨ Fonctionnalités](#features) &nbsp;•&nbsp;
[📸 Captures](#screenshots) &nbsp;•&nbsp;
[🛠️ Technologies](#tech) &nbsp;•&nbsp;
[🏗️ Architecture](#architecture) &nbsp;•&nbsp;
[🚀 Installation](#install) &nbsp;•&nbsp;
[🧭 Utilisation](#usage) &nbsp;•&nbsp;
[👥 Équipe](#team) &nbsp;•&nbsp;
[🎓 Contexte](#academic)

</div>

<br/>

<a id="about"></a>

## 🚌 À propos du projet

**BusWatch Campus** est une application mobile **Flutter & Dart** qui permet aux étudiants de **consulter les lignes de bus desservant les campus de Nador**. Pour chaque ligne, l'application affiche :

| 📍 | 🚦 | 👥 | 🕒 |
| :---: | :---: | :---: | :---: |
| **Dernier arrêt signalé** | **État du bus** | **Niveau d'affluence** | **ETA aux arrêts suivants** |

Toutes ces informations proviennent de **signalements collaboratifs** enregistrés localement dans une base **SQLite**, sans connexion internet.

> [!NOTE]
> **Périmètre retenu : groupe de 3 étudiants (socle de base SQLite).**
> Conformément au cahier des charges pour un groupe de 3 étudiants, l'application repose **exclusivement sur une base locale SQLite hors-ligne** : sans Firebase, sans authentification, sans système de votes et sans écran de statistiques.

> [!WARNING]
> **Données de démonstration.** Les 4 lignes, les arrêts et les durées inter-arrêts de Nador intégrés sont des **données de démonstration à but académique** et ne constituent **pas des horaires officiels**.

<br/>

<a id="features"></a>

## ✨ Fonctionnalités principales

### 🗄️ Base locale SQLite (`sqflite` + `path`)

- **3 tables relationnelles** : `bus_lines`, `bus_stops`, `reports`.
- **Peuplement automatique au démarrage** (`DemoSeeder`) avec **4 lignes de démonstration** à Nador : `L12`, `L04`, `L08`, `L15`.
- Chaque ligne comporte **5 à 7 arrêts ordonnés** : `Gare Routière`, `Centre-Ville`, `Bibliothèque`, `Cité Universitaire`, `Faculté des Sciences`, `EST Nador`, `Corniche Nador`, `Hay Al Matar`, `Al Aaroui`, etc.

### 🏠 Écran d'accueil (`HomeScreen`)

- 🔎 Barre de recherche instantanée par **code/nom de ligne** ou par **nom d'arrêt**.
- 🚌 Cartes des lignes affichant le **dernier signalement**, le **niveau d'affluence** et le **prochain ETA**.
- 📰 Fil chronologique des **derniers signalements**, avec **filtre par ligne**.

### 🗺️ Écran détail de ligne (`LineDetailScreen`)

- Résumé du dernier bus signalé : **arrêt, heure, état, affluence**, ainsi que le **prochain arrêt estimé**.
- Chronologie visuelle des arrêts avec les repères suivants :

| Repère | Signification |
| :--- | :--- |
| ✅ `Déjà passé` | Le bus a déjà desservi cet arrêt |
| 📍 `Dernière position signalée` | Dernier arrêt où le bus a été signalé |
| 🕒 `ETA HH:mm` | Heure d'arrivée estimée à l'arrêt |
| ⚠️ `Perturbé` | Bus signalé en panne : ETA suspendu |

### 🧮 Calcul automatique d'ETA (`EtaCalculator`)

- **Additionne les durées inter-arrêts** (`mins_from_prev`) à partir de l'heure du dernier signalement pour estimer le passage aux arrêts suivants, au format `HH:mm`.
- **Suspend le calcul** d'ETA vers les arrêts suivants lorsqu'un bus est signalé `EN PANNE`.

```mermaid
flowchart LR
    A["📍 Dernier signalement<br/>(arrêt + heure)"] --> B{"🚦 État du bus ?"}
    B -- "PANNE" --> C["⚠️ ETA suspendu<br/>arrêts suivants : Perturbé"]
    B -- "PASSAGE / COMPLET / RETARD" --> D["➕ Somme des durées<br/>inter-arrêts (mins_from_prev)"]
    D --> E["🕒 ETA affiché<br/>au format HH:mm"]

    style A fill:#E3F2FD,stroke:#1565C0,color:#0D47A1
    style B fill:#FFF8E1,stroke:#FFC107,color:#0D47A1
    style C fill:#FFEBEE,stroke:#E53935,color:#B71C1C
    style D fill:#E3F2FD,stroke:#1565C0,color:#0D47A1
    style E fill:#E8F5E9,stroke:#43A047,color:#1B5E20
```

### 📝 Formulaire de signalement rapide (`AddReportScreen`)

Le signalement se fait en **4 sélections rapides** :

| 🚌 Ligne | 🚏 Arrêt | 🚦 État | 👥 Affluence |
| :---: | :---: | :---: | :---: |
| Ligne concernée | Arrêt concerné | `PASSAGE`<br/>`COMPLET`<br/>`RETARD`<br/>`PANNE` | `1 : Faible`<br/>`2 : Moyenne`<br/>`3 : Élevée` |

**🛡️ Protection anti-spam (2 minutes)** : tout nouveau signalement sur la **même ligne** est bloqué pendant **120 secondes** après le dernier signalement, avec un **compte à rebours en direct**.

```mermaid
flowchart LR
    A["📝 Nouveau signalement"] --> B{"⏱️ Dernier signalement<br/>sur la même ligne<br/>il y a moins de 120 s ?"}
    B -- "Oui" --> C["⏳ Bloqué<br/>compte à rebours en direct"]
    B -- "Non" --> D["✅ Signalement enregistré<br/>dans SQLite"]

    style A fill:#E3F2FD,stroke:#1565C0,color:#0D47A1
    style B fill:#FFF8E1,stroke:#FFC107,color:#0D47A1
    style C fill:#FFEBEE,stroke:#E53935,color:#B71C1C
    style D fill:#E8F5E9,stroke:#43A047,color:#1B5E20
```

<br/>

<a id="screenshots"></a>

## 📸 Captures d'écran

Les captures d'écran de l'application seront ajoutées ici. Les trois écrans de l'application sont :

| 🏠 Accueil | 🗺️ Détail de ligne | 📝 Nouveau signalement |
| :---: | :---: | :---: |
| `HomeScreen` | `LineDetailScreen` | `AddReportScreen` |
| Recherche, cartes des lignes et fil des signalements | Résumé du dernier bus et chronologie des arrêts avec ETA | Formulaire rapide avec protection anti-spam |

<!--
Pour ajouter vos captures : placez vos images dans docs/screenshots/ puis remplacez le tableau ci-dessus par :

<div align="center">
  <img src="docs/screenshots/home.png" width="250" alt="Écran d'accueil"/>
  <img src="docs/screenshots/line_detail.png" width="250" alt="Détail d'une ligne"/>
  <img src="docs/screenshots/add_report.png" width="250" alt="Nouveau signalement"/>
</div>
-->

<br/>

<a id="tech"></a>

## 🛠️ Technologies utilisées

<div align="center">

<img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter"/>
<img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart"/>
<img src="https://img.shields.io/badge/SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white" alt="SQLite"/>
<img src="https://img.shields.io/badge/Material_3-1565C0?style=for-the-badge&logo=materialdesign&logoColor=white" alt="Material 3"/>

</div>

### 📦 Packages

| Package | Rôle dans l'application |
| :--- | :--- |
| ![sqflite](https://img.shields.io/badge/sqflite-003B57?style=flat-square&logo=sqlite&logoColor=white) | Base de données locale SQLite (création des tables, requêtes et persistance hors-ligne) |
| ![path](https://img.shields.io/badge/path-0175C2?style=flat-square&logo=dart&logoColor=white) | Construction sécurisée du chemin du fichier de base de données |
| ![intl](https://img.shields.io/badge/intl-1565C0?style=flat-square&logo=dart&logoColor=white) | Formatage des heures `HH:mm` pour l'affichage des ETA et signalements |
| ![material_ui](https://img.shields.io/badge/material__ui-1E88E5?style=flat-square&logo=materialdesign&logoColor=white) | Composants Material 3 de l'interface utilisateur |
| ![sqflite_common_ffi](https://img.shields.io/badge/sqflite__common__ffi-6C757D?style=flat-square&logo=sqlite&logoColor=white) *(dev)* | Exécution des tests SQLite en mémoire sur poste de développement |

<br/>

<a id="architecture"></a>

## 🏗️ Architecture du projet

### 🔀 Vue d'ensemble (schéma simplifié)

```mermaid
flowchart TB
    subgraph UI["🎨 Interface utilisateur"]
        direction LR
        SC["screens/<br/>Home · LineDetail · AddReport"]
        WD["widgets/<br/>cartes · badges · timeline"]
    end

    subgraph SV["⚙️ Services"]
        direction LR
        ETA["EtaCalculator"]
        SPAM["AntiSpamService"]
    end

    subgraph DT["🗄️ Données"]
        direction LR
        REPO["BusRepository"]
        HELPER["DbHelper"]
        SEED["DemoSeeder"]
        DB[("SQLite<br/>bus_lines · bus_stops · reports")]
    end

    SC --> WD
    SC --> SV
    SC --> REPO
    REPO --> HELPER --> DB
    SEED -- "peuplement au démarrage" --> DB

    style UI fill:#E3F2FD,stroke:#1565C0,color:#0D47A1
    style SV fill:#FFF8E1,stroke:#FFC107,color:#0D47A1
    style DT fill:#E8EAF6,stroke:#0D47A1,color:#0D47A1
```

### 📂 Arborescence du dossier `lib/`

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

<br/>

<a id="install"></a>

## 🚀 Installation et lancement

> [!TIP]
> Il vous faut le **SDK Flutter** installé, ainsi qu'un **émulateur ou un appareil Android**.

**1️⃣ Vérifier l'environnement Flutter**

```bash
flutter doctor
```

**2️⃣ Installer les dépendances**

```bash
flutter pub get
```

**3️⃣ Analyser et exécuter les tests**

```bash
flutter analyze
flutter test
```

**4️⃣ Lancer l'application sur un émulateur ou appareil Android**

```bash
flutter run
```

**5️⃣ Générer l'APK Release**

```bash
flutter build apk --release
```

📦 L'exécutable généré se trouve dans :

```text
build/app/outputs/flutter-apk/app-release.apk
```

<br/>

<a id="usage"></a>

## 🧭 Comment utiliser l'application

| Étape | Action | Écran |
| :---: | :--- | :--- |
| **1** 🔎 | **Rechercher** une ligne (code ou nom) ou un arrêt. Les lignes de démonstration sont `L12`, `L04`, `L08` et `L15`. | `HomeScreen` |
| **2** 🚌 | **Consulter** les cartes des lignes : dernier signalement, affluence et prochain ETA. Le fil des derniers signalements peut être filtré par ligne. | `HomeScreen` |
| **3** 🗺️ | **Ouvrir une ligne** pour voir le dernier bus signalé et la chronologie des arrêts (`Déjà passé`, `Dernière position signalée`, `ETA HH:mm`, `Perturbé`). | `LineDetailScreen` |
| **4** 📝 | **Signaler un bus** en choisissant la ligne, l'arrêt, l'état (`PASSAGE`, `COMPLET`, `RETARD`, `PANNE`) et l'affluence (1 à 3). | `AddReportScreen` |
| **5** ⏳ | Si un signalement a déjà été fait sur la **même ligne** il y a moins de 2 minutes, un **compte à rebours** s'affiche jusqu'à la fin du blocage. | `AddReportScreen` |

<br/>

<a id="team"></a>

## 👥 Équipe

<div align="center">

| 👨‍💻 Zemzami Mohamed | 👨‍💻 Adarraz Abdellah | 👨‍💻 Al Yarrudi Moustafa |
| :---: | :---: | :---: |
| Étudiant ILCS | Étudiant ILCS | Étudiant ILCS |

</div>

### 🧩 Répartition des rôles (groupe de 3 étudiants)

| Étudiant | Rôle principal | Réalisations |
| :--- | :--- | :--- |
| 🗄️ **Étudiant 1** | Base de données & Architecture | Schéma SQLite (`db_helper.dart`), modèles (`bus_line.dart`, `bus_stop.dart`, `report.dart`), jeu de données Nador (`demo_seeder.dart`) et dépôt (`bus_repository.dart`). |
| ⚙️ **Étudiant 2** | Logique métier & Qualité | Algorithme ETA (`eta_calculator.dart`), garde-fou anti-spam 2 minutes (`anti_spam_service.dart`), tests unitaires et tests d'intégration SQLite. |
| 🎨 **Étudiant 3** | Interface Utilisateur & Livrables | Charte Bleu & Blanc (`app_theme.dart`), écrans (`home_screen.dart`, `line_detail_screen.dart`, `add_report_screen.dart`), widgets réutilisables, documentation et build APK. |

<br/>

<a id="academic"></a>

## 🎓 Contexte académique

Projet réalisé dans le cadre du module **Développement Mobile**.

| | |
| :--- | :--- |
| 🏫 **Établissement** | École Supérieure de Technologie de Nador |
| 🎓 **Filière** | ILCS — Semestre 3 |
| 📚 **Module** | Développement Mobile |
| 👨‍🏫 **Professeur encadrant** | RABHI Ouzayr |
| 📅 **Année universitaire** | 2025/2026 |
| 📱 **Technologies** | Flutter & Dart |

<br/>

<div align="center">

<img src="https://img.shields.io/badge/Fait_avec-Flutter_%26_Dart-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Fait avec Flutter et Dart"/>
<img src="https://img.shields.io/badge/EST-Nador-0D47A1?style=for-the-badge&logo=googlescholar&logoColor=white" alt="EST Nador"/>

**BusWatch Campus** · Nador · 2025/2026

</div>
