import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/anti_spam_service.dart';
import '../services/eta_calculator.dart';
import 'db_helper.dart';

/// Modèle d'affichage complet d'une ligne pour l'écran d'accueil.
class LineOverview {
  final BusLine line;
  final List<BusStop> stops;
  final Report? latestReport;
  final LineEtaSummary etaSummary;

  const LineOverview({
    required this.line,
    required this.stops,
    required this.latestReport,
    required this.etaSummary,
  });
}

/// Dépôt de données centralisant l'accès SQLite aux lignes, arrêts et signalements.
class BusRepository {
  final DbHelper _dbHelper;

  BusRepository({DbHelper? dbHelper}) : _dbHelper = dbHelper ?? DbHelper.instance;

  /// Récupère toutes les lignes triées par code.
  Future<List<BusLine>> getAllLines() async {
    final db = await _dbHelper.database;
    final rows = await db.query('bus_lines', orderBy: 'id ASC');
    return rows.map(BusLine.fromMap).toList();
  }

  /// Recherche les lignes correspondant à un texte (code, trajet ou nom d'arrêt).
  Future<List<BusLine>> searchLines(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return getAllLines();
    }

    final db = await _dbHelper.database;
    final pattern = '%$trimmed%';
    final rows = await db.rawQuery('''
      SELECT DISTINCT bl.*
      FROM bus_lines bl
      LEFT JOIN bus_stops bs ON bs.line_id = bl.id
      WHERE bl.code LIKE ? COLLATE NOCASE
         OR bl.name LIKE ? COLLATE NOCASE
         OR bs.name LIKE ? COLLATE NOCASE
      ORDER BY bl.id ASC
    ''', [pattern, pattern, pattern]);

    return rows.map(BusLine.fromMap).toList();
  }

  /// Récupère une ligne par son identifiant.
  Future<BusLine?> getLineById(int lineId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'bus_lines',
      where: 'id = ?',
      whereArgs: [lineId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return BusLine.fromMap(rows.first);
  }

  /// Récupère la liste ordonnée des arrêts d'une ligne.
  Future<List<BusStop>> getStopsForLine(int lineId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'bus_stops',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'stop_order ASC',
    );
    return rows.map(BusStop.fromMap).toList();
  }

  /// Récupère le dernier signalement enregistré sur une ligne.
  Future<Report?> getLatestReportForLine(int lineId) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'reports',
      where: 'line_id = ?',
      whereArgs: [lineId],
      orderBy: 'created_at DESC, id DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return Report.fromMap(rows.first);
  }

  /// Récupère les vues synthétiques de toutes les lignes (filtrées par [query] si fourni).
  Future<List<LineOverview>> getLineOverviews({
    String query = '',
    DateTime? now,
  }) async {
    final lines = await searchLines(query);
    final overviews = <LineOverview>[];

    for (final line in lines) {
      final stops = await getStopsForLine(line.id!);
      final latestReport = await getLatestReportForLine(line.id!);
      final etaSummary = EtaCalculator.calculate(
        stops: stops,
        latestReport: latestReport,
        now: now,
      );
      overviews.add(LineOverview(
        line: line,
        stops: stops,
        latestReport: latestReport,
        etaSummary: etaSummary,
      ));
    }

    return overviews;
  }

  /// Récupère les derniers signalements enrichis pour le fil d'actualité.
  Future<List<ReportDetail>> getRecentReports({
    int limit = 20,
    int? lineId,
  }) async {
    final db = await _dbHelper.database;
    final whereClause = lineId != null ? 'WHERE r.line_id = ?' : '';
    final args = <Object>[
      ?lineId,
      limit,
    ];

    final rows = await db.rawQuery('''
      SELECT
        r.*,
        bl.code AS line_code,
        bl.name AS line_name,
        bl.color_hex AS line_color_hex,
        bs.name AS stop_name
      FROM reports r
      INNER JOIN bus_lines bl ON bl.id = r.line_id
      INNER JOIN bus_stops bs ON bs.id = r.stop_id
      $whereClause
      ORDER BY r.created_at DESC, r.id DESC
      LIMIT ?
    ''', args);

    return rows.map(ReportDetail.fromJoinedMap).toList();
  }

  /// Récupère les derniers signalements d'une ligne précise.
  Future<List<ReportDetail>> getReportsForLine(int lineId, {int limit = 10}) {
    return getRecentReports(limit: limit, lineId: lineId);
  }

  /// Vérifie le délai anti-spam de 2 minutes sur une ligne donnée.
  Future<AntiSpamCheckResult> checkAntiSpam(int lineId, {DateTime? now}) async {
    final latest = await getLatestReportForLine(lineId);
    return AntiSpamService.check(latestReport: latest, now: now);
  }

  /// Enregistre un nouveau signalement après vérification du garde-fou anti-spam (2 min).
  Future<Report> addReport({
    required int lineId,
    required int stopId,
    required BusStatus status,
    required int crowdLevel,
    DateTime? createdAt,
  }) async {
    final timestamp = createdAt ?? DateTime.now();
    final check = await checkAntiSpam(lineId, now: timestamp);
    if (check.isBlocked) {
      throw AntiSpamException(
        lineId: lineId,
        remainingSeconds: check.remainingSeconds,
      );
    }

    final db = await _dbHelper.database;
    final report = Report(
      lineId: lineId,
      stopId: stopId,
      status: status,
      crowdLevel: crowdLevel,
      createdAt: timestamp,
    );

    final id = await db.insert('reports', report.toMap());
    return Report(
      id: id,
      lineId: report.lineId,
      stopId: report.stopId,
      status: report.status,
      crowdLevel: report.crowdLevel,
      createdAt: report.createdAt,
    );
  }
}
