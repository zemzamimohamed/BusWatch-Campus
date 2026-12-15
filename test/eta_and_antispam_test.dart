import 'package:buswatch_campus/models/bus_stop.dart';
import 'package:buswatch_campus/models/report.dart';
import 'package:buswatch_campus/services/anti_spam_service.dart';
import 'package:buswatch_campus/services/eta_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EtaCalculator', () {
    final stops = [
      const BusStop(id: 1, lineId: 1, name: 'Gare', stopOrder: 1, minsFromPrev: 0),
      const BusStop(id: 2, lineId: 1, name: 'Centre-Ville', stopOrder: 2, minsFromPrev: 5),
      const BusStop(id: 3, lineId: 1, name: 'Bibliothèque', stopOrder: 3, minsFromPrev: 6),
      const BusStop(id: 4, lineId: 1, name: 'Cité U', stopOrder: 4, minsFromPrev: 8),
      const BusStop(id: 5, lineId: 1, name: 'Faculté', stopOrder: 5, minsFromPrev: 4),
    ];

    test('calcule les ETA exacts selon exemple du cahier des charges', () {
      final reportTime = DateTime(2026, 12, 15, 8, 10);
      final report = Report(
        id: 10,
        lineId: 1,
        stopId: 2,
        status: BusStatus.passage,
        crowdLevel: 2,
        createdAt: reportTime,
      );

      final summary = EtaCalculator.calculate(
        stops: stops,
        latestReport: report,
        now: DateTime(2026, 12, 15, 8, 12),
      );

      expect(summary.reportedStop?.name, 'Centre-Ville');
      expect(summary.nextStop?.name, 'Bibliothèque');

      expect(summary.stopsEta[0].status, StopEtaStatus.passed);
      expect(summary.stopsEta[1].status, StopEtaStatus.reported);
      expect(EtaCalculator.formatTime(summary.stopsEta[1].estimatedTime!), '08:10');

      expect(summary.stopsEta[2].status, StopEtaStatus.upcoming);
      expect(EtaCalculator.formatTime(summary.stopsEta[2].estimatedTime!), '08:16');
      expect(summary.stopsEta[2].minutesRemainingFromNow, 4);

      expect(EtaCalculator.formatTime(summary.stopsEta[3].estimatedTime!), '08:24');
      expect(EtaCalculator.formatTime(summary.stopsEta[4].estimatedTime!), '08:28');
    });

    test('suspend les ETA suivants lorsque le bus est en PANNE', () {
      final report = Report(
        id: 11,
        lineId: 1,
        stopId: 2,
        status: BusStatus.panne,
        crowdLevel: 3,
        createdAt: DateTime(2026, 12, 15, 9, 0),
      );

      final summary = EtaCalculator.calculate(
        stops: stops,
        latestReport: report,
        now: DateTime(2026, 12, 15, 9, 5),
      );

      expect(summary.stopsEta[0].status, StopEtaStatus.passed);
      expect(summary.stopsEta[1].status, StopEtaStatus.reported);
      expect(summary.stopsEta[2].status, StopEtaStatus.disrupted);
      expect(summary.stopsEta[2].estimatedTime, isNull);
      expect(summary.nextStopEta, isNull);
    });
  });

  group('AntiSpamService', () {
    test('autorise si aucun signalement précédent', () {
      final result = AntiSpamService.check(latestReport: null);
      expect(result.isAllowed, isTrue);
      expect(result.remainingSeconds, 0);
    });

    test('bloque pendant 2 minutes après le dernier signalement sur la même ligne', () {
      final t0 = DateTime(2026, 12, 15, 10, 0, 0);
      final latest = Report(
        id: 1,
        lineId: 1,
        stopId: 1,
        status: BusStatus.passage,
        crowdLevel: 1,
        createdAt: t0,
      );

      final at45s = AntiSpamService.check(
        latestReport: latest,
        now: t0.add(const Duration(seconds: 45)),
      );
      expect(at45s.isBlocked, isTrue);
      expect(at45s.remainingSeconds, 75);

      final at120s = AntiSpamService.check(
        latestReport: latest,
        now: t0.add(const Duration(seconds: 120)),
      );
      expect(at120s.isAllowed, isTrue);
      expect(at120s.remainingSeconds, 0);
    });
  });
}
