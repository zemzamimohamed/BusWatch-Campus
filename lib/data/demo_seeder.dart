import 'package:sqflite/sqflite.dart';

/// Définition d'un arrêt pour le jeu de données de démonstration.
class _SeedStop {
  final String name;
  final int minsFromPrev;
  const _SeedStop(this.name, this.minsFromPrev);
}

/// Définition d'une ligne de démonstration à Nador.
class _SeedRoute {
  final String code;
  final String name;
  final String colorHex;
  final List<_SeedStop> stops;
  const _SeedRoute({
    required this.code,
    required this.name,
    required this.colorHex,
    required this.stops,
  });
}

/// Peuple la base SQLite avec des lignes et signalements de démonstration (Nador).
/// Note : ces trajets et durées sont fictifs à des fins de démonstration académique.
class DemoSeeder {
  static const List<_SeedRoute> _routes = [
    _SeedRoute(
      code: 'L12',
      name: 'Gare Routière — Centre-Ville — EST Nador',
      colorHex: '#1565C0',
      stops: [
        _SeedStop('Gare Routière', 0),
        _SeedStop('Centre-Ville', 6),
        _SeedStop('Bibliothèque', 5),
        _SeedStop('Cité Universitaire', 7),
        _SeedStop('Faculté des Sciences', 4),
        _SeedStop('EST Nador', 5),
      ],
    ),
    _SeedRoute(
      code: 'L04',
      name: 'Corniche Nador — Centre-Ville — Campus Selouane',
      colorHex: '#0288D1',
      stops: [
        _SeedStop('Corniche Nador', 0),
        _SeedStop('Marché Central', 5),
        _SeedStop('Centre-Ville', 4),
        _SeedStop('Rond-Point Taza', 6),
        _SeedStop('Cité Universitaire', 8),
        _SeedStop('Campus Selouane', 5),
      ],
    ),
    _SeedRoute(
      code: 'L08',
      name: 'Hay Al Matar — Hôpital Hassani — EST Nador',
      colorHex: '#00838F',
      stops: [
        _SeedStop('Hay Al Matar', 0),
        _SeedStop('Boulevard Hassan II', 5),
        _SeedStop('Hôpital Hassani', 6),
        _SeedStop('Gare Routière', 7),
        _SeedStop('EST Nador', 8),
      ],
    ),
    _SeedRoute(
      code: 'L15',
      name: 'Al Aaroui — Selouane — Faculté des Sciences',
      colorHex: '#283593',
      stops: [
        _SeedStop('Al Aaroui Centre', 0),
        _SeedStop('Zone Industrielle', 7),
        _SeedStop('Entrée Selouane', 6),
        _SeedStop('EST Nador', 4),
        _SeedStop('Cité Universitaire', 5),
        _SeedStop('Bibliothèque', 3),
        _SeedStop('Faculté des Sciences', 4),
      ],
    ),
  ];

  /// Insère les données initiales uniquement si la table `bus_lines` est vide.
  static Future<void> seedIfEmpty(Database db) async {
    final result = await db.rawQuery('SELECT COUNT(*) AS cnt FROM bus_lines');
    final count = Sqflite.firstIntValue(result) ?? 0;
    if (count == 0) {
      await seed(db);
    }
  }

  /// Insère les 4 lignes de bus de Nador, leurs arrêts ordonnés et des signalements initiaux.
  static Future<void> seed(Database db, {DateTime? now}) async {
    final baseTime = now ?? DateTime.now();

    await db.transaction((txn) async {
      final Map<String, List<int>> lineStopIds = {};
      final Map<String, int> lineIds = {};

      for (final route in _routes) {
        final lineId = await txn.insert('bus_lines', {
          'code': route.code,
          'name': route.name,
          'color_hex': route.colorHex,
        });
        lineIds[route.code] = lineId;

        final stopIds = <int>[];
        for (var i = 0; i < route.stops.length; i++) {
          final stop = route.stops[i];
          final stopId = await txn.insert('bus_stops', {
            'line_id': lineId,
            'name': stop.name,
            'stop_order': i + 1,
            'mins_from_prev': stop.minsFromPrev,
          });
          stopIds.add(stopId);
        }
        lineStopIds[route.code] = stopIds;
      }

      // Signalements initiaux espacés (> 3 min) afin que l'utilisateur puisse tester
      // immédiatement un nouveau signalement sans être bloqué par l'anti-spam.
      final initialReports = [
        {
          'line_id': lineIds['L12']!,
          'stop_id': lineStopIds['L12']![1], // Centre-Ville
          'status': 'PASSAGE',
          'crowd_level': 2,
          'created_at':
              baseTime.subtract(const Duration(minutes: 4)).toIso8601String(),
        },
        {
          'line_id': lineIds['L04']!,
          'stop_id': lineStopIds['L04']![1], // Marché Central
          'status': 'RETARD',
          'crowd_level': 3,
          'created_at':
              baseTime.subtract(const Duration(minutes: 9)).toIso8601String(),
        },
        {
          'line_id': lineIds['L08']!,
          'stop_id': lineStopIds['L08']![2], // Hôpital Hassani
          'status': 'COMPLET',
          'crowd_level': 3,
          'created_at':
              baseTime.subtract(const Duration(minutes: 14)).toIso8601String(),
        },
        {
          'line_id': lineIds['L15']!,
          'stop_id': lineStopIds['L15']![2], // Entrée Selouane
          'status': 'PASSAGE',
          'crowd_level': 1,
          'created_at':
              baseTime.subtract(const Duration(minutes: 6)).toIso8601String(),
        },
      ];

      for (final report in initialReports) {
        await txn.insert('reports', report);
      }
    });
  }
}
