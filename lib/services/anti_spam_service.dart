import '../models/report.dart';

/// Exception levée lorsqu'un utilisateur tente de publier un signalement
/// sur la même ligne avant l'expiration du délai anti-spam de 2 minutes.
class AntiSpamException implements Exception {
  final int remainingSeconds;
  final int lineId;

  const AntiSpamException({
    required this.lineId,
    required this.remainingSeconds,
  });

  String get userMessage {
    final mins = remainingSeconds ~/ 60;
    final secs = remainingSeconds % 60;
    if (mins > 0 && secs > 0) {
      return 'Veuillez patienter $mins min ${secs}s avant un nouveau signalement sur cette ligne.';
    } else if (mins > 0) {
      return 'Veuillez patienter $mins min avant un nouveau signalement sur cette ligne.';
    }
    return 'Veuillez patienter ${secs}s avant un nouveau signalement sur cette ligne.';
  }

  @override
  String toString() => 'AntiSpamException($userMessage)';
}

/// Résultat de la vérification anti-spam sur une ligne.
class AntiSpamCheckResult {
  final bool isBlocked;
  final int remainingSeconds;

  const AntiSpamCheckResult({
    required this.isBlocked,
    required this.remainingSeconds,
  });

  bool get isAllowed => !isBlocked;
}

/// Garde-fou anti-spam : bloque un nouveau signalement sur la même ligne
/// pendant 2 minutes (120 secondes) après le dernier signalement.
class AntiSpamService {
  static const Duration cooldownDuration = Duration(minutes: 2);

  /// Vérifie si un signalement est autorisé pour une ligne à partir de [latestReport].
  static AntiSpamCheckResult check({
    required Report? latestReport,
    DateTime? now,
  }) {
    if (latestReport == null) {
      return const AntiSpamCheckResult(isBlocked: false, remainingSeconds: 0);
    }

    final current = now ?? DateTime.now();
    final elapsed = current.difference(latestReport.createdAt);

    if (elapsed.isNegative) {
      return AntiSpamCheckResult(
        isBlocked: true,
        remainingSeconds: cooldownDuration.inSeconds,
      );
    }

    if (elapsed < cooldownDuration) {
      final remaining = cooldownDuration - elapsed;
      final seconds = remaining.inSeconds > 0 ? remaining.inSeconds : 1;
      return AntiSpamCheckResult(
        isBlocked: true,
        remainingSeconds: seconds,
      );
    }

    return const AntiSpamCheckResult(isBlocked: false, remainingSeconds: 0);
  }
}
