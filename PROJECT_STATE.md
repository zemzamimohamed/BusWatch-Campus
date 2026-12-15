# PROJECT_STATE.md — BusWatch Campus

## Contexte
- Application Flutter collaborative de suivi des bus universitaires (Nador) — Périmètre **Groupe de 3 étudiants** (Socle SQLite uniquement : pas de Firebase, pas d'authentification, pas de votes, pas de statistiques).
- Langue de l'interface : **100 % Français**.
- Identité visuelle : **Bleu & Blanc** (Material 3).

## Progression
- [x] Initialisation du projet Flutter (`buswatch_campus`, org `com.estnador.buswatch`)
- [x] Dépendances (`sqflite`, `path`, `intl`, `material_ui`, `sqflite_common_ffi` en dev)
- [x] Modèles (`bus_line.dart`, `bus_stop.dart`, `report.dart`)
- [x] Base SQLite, seeder Nador (4 lignes, 5–7 arrêts/ligne) et Repository
- [x] Services (`eta_calculator.dart`, `anti_spam_service.dart`)
- [x] Écrans (`home_screen.dart`, `line_detail_screen.dart`, `add_report_screen.dart`) & Widgets
- [x] Tests unitaires, SQLite & widgets (`8/8` réussis) + `flutter analyze` (`0` erreur)
- [x] Build APK release (`build/app/outputs/flutter-apk/app-release.apk`, 51,9 Mo)
- [x] Documentation (`README.md`, `docs/Rapport_BusWatch_Campus.pdf`, `docs/Presentation_BusWatch_Campus.pdf`, `docs/presentation_buswatch_campus.html`)
