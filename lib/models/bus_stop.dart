/// Représente un arrêt ordonné appartenant à une ligne de bus.
class BusStop {
  final int? id;
  final int lineId;
  final String name;
  final int stopOrder;
  final int minsFromPrev;

  const BusStop({
    this.id,
    required this.lineId,
    required this.name,
    required this.stopOrder,
    required this.minsFromPrev,
  });

  /// Convertit l'objet en Map pour l'insertion dans SQLite.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'line_id': lineId,
      'name': name,
      'stop_order': stopOrder,
      'mins_from_prev': minsFromPrev,
    };
  }

  /// Construit une instance [BusStop] depuis une ligne SQLite.
  factory BusStop.fromMap(Map<String, dynamic> map) {
    return BusStop(
      id: map['id'] as int?,
      lineId: map['line_id'] as int,
      name: map['name'] as String,
      stopOrder: map['stop_order'] as int,
      minsFromPrev: map['mins_from_prev'] as int,
    );
  }

  BusStop copyWith({
    int? id,
    int? lineId,
    String? name,
    int? stopOrder,
    int? minsFromPrev,
  }) {
    return BusStop(
      id: id ?? this.id,
      lineId: lineId ?? this.lineId,
      name: name ?? this.name,
      stopOrder: stopOrder ?? this.stopOrder,
      minsFromPrev: minsFromPrev ?? this.minsFromPrev,
    );
  }
}
