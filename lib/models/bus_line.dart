/// Représente une ligne de bus universitaire dans BusWatch Campus.
class BusLine {
  final int? id;
  final String code;
  final String name;
  final String colorHex;

  const BusLine({
    this.id,
    required this.code,
    required this.name,
    required this.colorHex,
  });

  /// Convertit l'objet en Map pour l'insertion dans SQLite.
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'code': code,
      'name': name,
      'color_hex': colorHex,
    };
  }

  /// Construit une instance [BusLine] depuis une ligne SQLite.
  factory BusLine.fromMap(Map<String, dynamic> map) {
    return BusLine(
      id: map['id'] as int?,
      code: map['code'] as String,
      name: map['name'] as String,
      colorHex: map['color_hex'] as String,
    );
  }

  /// Retourne la couleur entière ARGB prête pour `Color(...)`.
  int get colorValue {
    final cleaned = colorHex.replaceFirst('#', '').trim();
    final hex = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
    return int.tryParse(hex, radix: 16) ?? 0xFF1565C0;
  }

  BusLine copyWith({
    int? id,
    String? code,
    String? name,
    String? colorHex,
  }) {
    return BusLine(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
    );
  }
}
