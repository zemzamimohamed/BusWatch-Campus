import 'package:material_ui/material_ui.dart';

import '../data/bus_repository.dart';
import '../models/report.dart';
import '../services/eta_calculator.dart';
import '../theme/app_theme.dart';
import 'crowd_indicator.dart';
import 'status_badge.dart';

/// Carte présentant une ligne de bus, son dernier signalement et son prochain ETA.
class BusLineCard extends StatelessWidget {
  final LineOverview overview;
  final VoidCallback onTap;
  final String searchQuery;

  const BusLineCard({
    super.key,
    required this.overview,
    required this.onTap,
    this.searchQuery = '',
  });

  @override
  Widget build(BuildContext context) {
    final line = overview.line;
    final lineColor = Color(line.colorValue);
    final latestReport = overview.latestReport;
    final etaSummary = overview.etaSummary;
    final nextEta = etaSummary.nextStopEta;

    final matchedStops = searchQuery.trim().isEmpty
        ? <String>[]
        : overview.stops
            .where((s) =>
                s.name.toLowerCase().contains(searchQuery.trim().toLowerCase()))
            .map((s) => s.name)
            .toList();

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: lineColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      line.code,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          line.name,
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${overview.stops.length} arrêts',
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppTheme.textSecondary,
                  ),
                ],
              ),
              if (matchedStops.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.lightBlue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.place_rounded,
                        size: 14,
                        color: AppTheme.primaryBlue,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'Arrêt correspondant : ${matchedStops.join(', ')}',
                          style: const TextStyle(
                            color: AppTheme.darkBlue,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              const Divider(height: 1, color: AppTheme.borderLight),
              const SizedBox(height: 12),
              if (latestReport != null && etaSummary.reportedStop != null) ...[
                Row(
                  children: [
                    StatusBadge(status: latestReport.status, compact: true),
                    const Spacer(),
                    Text(
                      EtaCalculator.formatElapsed(latestReport.createdAt),
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(
                      Icons.my_location_rounded,
                      size: 15,
                      color: AppTheme.primaryBlue,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Signalé à ${etaSummary.reportedStop!.name} (${EtaCalculator.formatTime(latestReport.createdAt)})',
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    CrowdIndicator(level: latestReport.crowdLevel),
                    const Spacer(),
                    if (latestReport.status == BusStatus.panne)
                      const Text(
                        'Service arrêté',
                        style: TextStyle(
                          color: Color(0xFFDC2626),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    else if (nextEta != null && nextEta.estimatedTime != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppTheme.lightBlue,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'ETA ${nextEta.stop.name} : ${EtaCalculator.formatTime(nextEta.estimatedTime!)}',
                          style: const TextStyle(
                            color: AppTheme.darkBlue,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      )
                    else
                      const Text(
                        'Terminus atteint',
                        style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ] else ...[
                Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Aucun signalement récent sur cette ligne',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
