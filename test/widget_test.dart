import 'package:buswatch_campus/data/bus_repository.dart';
import 'package:buswatch_campus/data/db_helper.dart';
import 'package:buswatch_campus/main.dart';
import 'package:buswatch_campus/widgets/bus_line_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Fait avancer le moteur de test avec de vrais délais I/O pour SQLite FFI.
Future<void> pumpWithRealAsync(WidgetTester tester,
    {int steps = 12, int millisPerStep = 50}) async {
  for (var i = 0; i < steps; i++) {
    await tester.runAsync(
        () => Future<void>.delayed(Duration(milliseconds: millisPerStep)));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  sqfliteFfiInit();

  testWidgets(
      'Parcours principal : accueil, recherche, détail ligne et signalement',
      (WidgetTester tester) async {
    final dbHelper = DbHelper(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    final repository = BusRepository(dbHelper: dbHelper);

    await tester.runAsync(() async {
      await dbHelper.database;
    });

    await tester.pumpWidget(BusWatchCampusApp(repository: repository));
    await pumpWithRealAsync(tester);

    expect(find.text('BusWatch Campus'), findsOneWidget);
    expect(find.text('L12'), findsWidgets);
    expect(find.text('Signaler un bus'), findsOneWidget);

    // Recherche par nom d'arrêt
    await tester.enterText(find.byType(TextField), 'Corniche');
    await pumpWithRealAsync(tester, steps: 10);
    expect(find.byType(BusLineCard), findsOneWidget);
    expect(find.text('L04'), findsWidgets);

    // Effacer la recherche et ouvrir la carte de ligne L12
    await tester.tap(find.byIcon(Icons.close_rounded));
    await pumpWithRealAsync(tester, steps: 10);
    expect(find.byType(BusLineCard), findsAtLeastNWidgets(2));

    final l12Card = find.ancestor(
      of: find.text('L12'),
      matching: find.byType(BusLineCard),
    );
    await tester.ensureVisible(l12Card.first);
    await tester.tap(l12Card.first);
    await pumpWithRealAsync(tester, steps: 12);

    expect(find.text('Ligne L12'), findsOneWidget);
    expect(find.text('Arrêts ordonnés & ETA'), findsOneWidget);

    // Ouvrir le formulaire de signalement depuis le détail de ligne
    await tester.tap(find.text('Signaler (L12)'));
    await pumpWithRealAsync(tester, steps: 12);

    expect(find.text('Nouveau signalement'), findsOneWidget);
    expect(find.text('Publier le signalement'), findsOneWidget);

    await tester.ensureVisible(find.text('Publier le signalement'));
    await tester.tap(find.text('Publier le signalement'));
    await pumpWithRealAsync(tester, steps: 12);

    // Retour au détail ligne et vérification de la persistance
    expect(find.text('Ligne L12'), findsOneWidget);

    // Rouvrir le formulaire sur la même ligne : l'anti-spam 2 min doit bloquer
    await tester.tap(find.text('Signaler (L12)'));
    await pumpWithRealAsync(tester, steps: 10);

    expect(find.textContaining('Protection anti-spam (2 min) active'),
        findsOneWidget);

    await tester.runAsync(() => dbHelper.close());
  });
}
