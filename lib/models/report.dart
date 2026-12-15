/// États possibles d'un bus lors d'un signalement étudiant.
enum BusStatus {
  passage('PASSAGE', 'À l\'heure / Passage'),
  complet('COMPLET', 'Bus complet'),
  retard('RETARD', 'En retard'),
  panne('PANNE', 'En panne');

  final String dbValue;
  final String label;

  const BusStatus(this.dbValue, this.label);

  static BusStatus fromDb(String value) {
    return BusStatus.values.firstWhere(
      (s) => s.dbValue == value.toUpperCase(),
      orElse: () => BusStatus.passage,
    );
  }
}

/// Représente un signalement collaboratif publié par un étudiant.
class Report {
  final int? id;
  final int lineId;
  final int stopId;
  final BusStatus status;
  final int crowdLevel;
  final DateTime createdAt;

  const Report({
    this.id,
    required this.lineId,
    required this.stopId,
    required this.status,
    required this.crowdLevel,
    required this.createdAt,
  }) : assert(crowdLevel >= 1 && crowdLevel <= 3);

  /// Libellé français correspondant au niveau d'affluence (1 à 3).
  String get crowdLabel {
    switch (crowdLevel) {
      case 1:
        return 'Faible';
      case 2:
        return 'Moyenne';
      case 3:
        return 'Élevée';
      default:
        return 'Moyenne';
    }
  }

  /// Convertit l'objet en Map pour SQLite (horodatage ISO-8601).
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'line_id': lineId,
      'stop_id': stopId,
      'status': status.dbValue,
      'crowd_level': crowdLevel,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// Construit une instance [Report] depuis une ligne SQLite.
  factory Report.fromMap(Map<String, dynamic> map) {
    return Report(
      id: map['id'] as int?,
      lineId: map['line_id'] as int,
      stopId: map['stop_id'] as int,
      status: BusStatus.fromDb(map['status'] as String),
      crowdLevel: map['crowd_level'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

/// Vue enrichie d'un signalement avec le code de ligne et le nom d'arrêt.
class ReportDetail {
  final Report report;
  final String lineCode;
  final String lineName;
  final String lineColorHex;
  final String stopName;

  const ReportDetail({
    required this.report,
    required this.lineCode,
    required this.lineName,
    required this.lineColorHex,
    required this.stopName,
  });

  factory ReportDetail.fromJoinedMap(Map<String, dynamic> map) {
    return ReportDetail(
      report: Report.fromMap(map),
      lineCode: map['line_code'] as String,
      lineName: map['line_name'] as String,
      lineColorHex: map['line_color_hex'] as String,
      stopName: map['stop_name'] as String,
    );
  }
}
