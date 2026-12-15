import 'package:intl/intl.dart';

import '../models/bus_stop.dart';
import '../models/report.dart';

/// Statut calculé d'un arrêt sur la chronologie d'une ligne.
enum StopEtaStatus {
  noReport,
  passed,
  reported,
  upcoming,
  disrupted,
}

/// Résultat du calcul ETA pour un arrêt donné.
class StopEtaInfo {
  final BusStop stop;
  final StopEtaStatus status;
  final DateTime? estimatedTime;
  final int? minutesRemainingFromNow;
  final int? minutesFromReported;

  const StopEtaInfo({
    required this.stop,
    required this.status,
    this.estimatedTime,
    this.minutesRemainingFromNow,
    this.minutesFromReported,
  });
}

/// Résumé global d'une ligne à partir du dernier signalement.
class LineEtaSummary {
  final Report? latestReport;
  final BusStop? reportedStop;
  final BusStop? nextStop;
  final StopEtaInfo? nextStopEta;
  final List<StopEtaInfo> stopsEta;

  const LineEtaSummary({
    required this.latestReport,
    required this.reportedStop,
    required this.nextStop,
    required this.nextStopEta,
    required this.stopsEta,
  });
}

/// Calcule automatiquement l'heure d'arrivée estimée (ETA) pour chaque arrêt d'une ligne.
class EtaCalculator {
  static final DateFormat _hhmmFormat = DateFormat('HH:mm');

  /// Formate une heure en `HH:mm`.
  static String formatTime(DateTime dateTime) => _hhmmFormat.format(dateTime);

  /// Retourne une description relative lisible en français (ex: "Il y a 4 min").
  static String formatElapsed(DateTime dateTime, {DateTime? now}) {
    final current = now ?? DateTime.now();
    final diff = current.difference(dateTime);
    if (diff.inSeconds < 60) {
      return 'À l\'instant';
    }
    if (diff.inMinutes < 60) {
      return 'Il y a ${diff.inMinutes} min';
    }
    final hours = diff.inHours;
    final mins = diff.inMinutes % 60;
    if (mins == 0) {
      return 'Il y a $hours h';
    }
    return 'Il y a $hours h ${mins.toString().padLeft(2, '0')} min';
  }

  /// Calcule les ETA pour tous les arrêts ordonnés d'une ligne selon [latestReport].
  static LineEtaSummary calculate({
    required List<BusStop> stops,
    required Report? latestReport,
    DateTime? now,
  }) {
    final orderedStops = List<BusStop>.from(stops)
      ..sort((a, b) => a.stopOrder.compareTo(b.stopOrder));

    if (orderedStops.isEmpty || latestReport == null) {
      return LineEtaSummary(
        latestReport: latestReport,
        reportedStop: null,
        nextStop: null,
        nextStopEta: null,
        stopsEta: orderedStops
            .map((s) => StopEtaInfo(stop: s, status: StopEtaStatus.noReport))
            .toList(),
      );
    }

    final reportedIndex =
        orderedStops.indexWhere((s) => s.id == latestReport.stopId);
    if (reportedIndex == -1) {
      return LineEtaSummary(
        latestReport: latestReport,
        reportedStop: null,
        nextStop: null,
        nextStopEta: null,
        stopsEta: orderedStops
            .map((s) => StopEtaInfo(stop: s, status: StopEtaStatus.noReport))
            .toList(),
      );
    }

    final current = now ?? DateTime.now();
    final reportedStop = orderedStops[reportedIndex];
    final isBreakdown = latestReport.status == BusStatus.panne;

    final result = <StopEtaInfo>[];
    var runningTime = latestReport.createdAt;
    var cumulativeFromReported = 0;
    StopEtaInfo? nextStopEta;

    for (var i = 0; i < orderedStops.length; i++) {
      final stop = orderedStops[i];
      if (i < reportedIndex) {
        result.add(StopEtaInfo(
          stop: stop,
          status: StopEtaStatus.passed,
        ));
      } else if (i == reportedIndex) {
        result.add(StopEtaInfo(
          stop: stop,
          status: StopEtaStatus.reported,
          estimatedTime: latestReport.createdAt,
          minutesRemainingFromNow: 0,
          minutesFromReported: 0,
        ));
      } else if (isBreakdown) {
        result.add(StopEtaInfo(
          stop: stop,
          status: StopEtaStatus.disrupted,
        ));
      } else {
        cumulativeFromReported += stop.minsFromPrev;
        runningTime = runningTime.add(Duration(minutes: stop.minsFromPrev));
        final remaining = runningTime.difference(current).inMinutes;
        final info = StopEtaInfo(
          stop: stop,
          status: StopEtaStatus.upcoming,
          estimatedTime: runningTime,
          minutesRemainingFromNow: remaining,
          minutesFromReported: cumulativeFromReported,
        );
        result.add(info);
        nextStopEta ??= info;
      }
    }

    return LineEtaSummary(
      latestReport: latestReport,
      reportedStop: reportedStop,
      nextStop: nextStopEta?.stop,
      nextStopEta: nextStopEta,
      stopsEta: result,
    );
  }
}
