import 'package:material_ui/material_ui.dart';

import '../models/report.dart';

/// Badge coloré indiquant l'état actuel d'un bus.
class StatusBadge extends StatelessWidget {
  final BusStatus status;
  final bool compact;

  const StatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  static Color colorFor(BusStatus status) {
    switch (status) {
      case BusStatus.passage:
        return const Color(0xFF15803D);
      case BusStatus.complet:
        return const Color(0xFFD97706);
      case BusStatus.retard:
        return const Color(0xFFEA580C);
      case BusStatus.panne:
        return const Color(0xFFDC2626);
    }
  }

  static Color backgroundFor(BusStatus status) {
    switch (status) {
      case BusStatus.passage:
        return const Color(0xFFDCFCE7);
      case BusStatus.complet:
        return const Color(0xFFFEF3C7);
      case BusStatus.retard:
        return const Color(0xFFFFEDD5);
      case BusStatus.panne:
        return const Color(0xFFFEE2E2);
    }
  }

  static IconData iconFor(BusStatus status) {
    switch (status) {
      case BusStatus.passage:
        return Icons.directions_bus_rounded;
      case BusStatus.complet:
        return Icons.groups_rounded;
      case BusStatus.retard:
        return Icons.schedule_rounded;
      case BusStatus.panne:
        return Icons.build_circle_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fg = colorFor(status);
    final bg = backgroundFor(status);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconFor(status), size: compact ? 13 : 15, color: fg),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              color: fg,
              fontSize: compact ? 11.5 : 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
