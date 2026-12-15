import 'package:material_ui/material_ui.dart';

/// Indicateur visuel du niveau d'affluence (1 : Faible, 2 : Moyenne, 3 : Élevée).
class CrowdIndicator extends StatelessWidget {
  final int level;
  final bool showLabel;

  const CrowdIndicator({
    super.key,
    required this.level,
    this.showLabel = true,
  });

  String get _label {
    switch (level) {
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

  Color get _activeColor {
    switch (level) {
      case 1:
        return const Color(0xFF16A34A);
      case 2:
        return const Color(0xFFD97706);
      case 3:
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFFD97706);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 3; i++) ...[
          Icon(
            Icons.person_rounded,
            size: 16,
            color: i <= level ? _activeColor : const Color(0xFFCBD5E1),
          ),
        ],
        if (showLabel) ...[
          const SizedBox(width: 5),
          Text(
            'Affluence : $_label ($level/3)',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: _activeColor,
            ),
          ),
        ],
      ],
    );
  }
}
