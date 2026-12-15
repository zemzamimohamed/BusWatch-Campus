import 'package:buswatch_campus/data/bus_repository.dart';
import 'package:buswatch_campus/data/db_helper.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/services/anti_spam_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late DbHelper dbHelper;
  late BusRepository repository;

  setUp(() {
    dbHelper = DbHelper(
      databaseFactory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    repository = BusRepository(dbHelper: dbHelper);
  });

  tearDown(() async {
    await dbHelper.close();
  });

  test('initialise SQLite avec au moins 4 lignes Nador et 5 à 7 arrêts par ligne',
      () async {
    final lines = await repository.getAllLines();
    expect(lines.length, greaterThanOrEqualTo(4));

    for (final line in lines) {
      final stops = await repository.getStopsForLine(line.id!);
      expect(stops.length, inInclusiveRange(5, 7));
      for (var i = 0; i < stops.length; i++) {
        expect(stops[i].stopOrder, i + 1);
      }
    }
  });

  test('recherche par code de ligne et par nom d\'arrêt', () async {
    final byCode = await repository.searchLines('L12');
    expect(byCode.any((l) => l.code == 'L12'), isTrue);

    final byStop = await repository.searchLines('EST Nador');
    expect(byStop.length, greaterThanOrEqualTo(3));

    final byUniqueStop = await repository.searchLines('Corniche');
    expect(byUniqueStop.length, 1);
    expect(byUniqueStop.first.code, 'L04');
  });

  test('persiste un signalement et applique le blocage anti-spam de 2 minutes sur la même ligne',
      () async {
    final lines = await repository.getAllLines();
    final line1 = lines[0];
    final line2 = lines[1];
    final stops1 = await repository.getStopsForLine(line1.id!);
    final stops2 = await repository.getStopsForLine(line2.id!);

    final t0 = DateTime.now();
    final created = await repository.addReport(
      lineId: line1.id!,
      stopId: stops1.first.id!,
      status: BusStatus.retard,
      crowdLevel: 3,
      createdAt: t0,
    );

    expect(created.id, isNotNull);
    final latest = await repository.getLatestReportForLine(line1.id!);
    expect(latest?.id, created.id);
    expect(latest?.status, BusStatus.retard);
    expect(latest?.crowdLevel, 3);

    // Un nouveau signalement sur la même ligne 30s plus tard doit être bloqué.
    await expectLater(
      () => repository.addReport(
        lineId: line1.id!,
        stopId: stops1.last.id!,
        status: BusStatus.passage,
        crowdLevel: 1,
        createdAt: t0.add(const Duration(seconds: 30)),
      ),
      throwsA(isA<AntiSpamException>()),
    );

    // Une autre ligne reste autorisée immédiatement.
    final otherLineReport = await repository.addReport(
      lineId: line2.id!,
      stopId: stops2.first.id!,
      status: BusStatus.complet,
      crowdLevel: 3,
      createdAt: t0.add(const Duration(seconds: 30)),
    );
    expect(otherLineReport.lineId, line2.id);

    // Après 2 minutes, la ligne 1 redevient disponible.
    final after2Min = await repository.addReport(
      lineId: line1.id!,
      stopId: stops1[2].id!,
      status: BusStatus.passage,
      crowdLevel: 2,
      createdAt: t0.add(const Duration(minutes: 2, seconds: 1)),
    );
    expect(after2Min.status, BusStatus.passage);
  });
}
