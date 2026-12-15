import 'package:material_ui/material_ui.dart';

import '../models/report.dart';
import '../services/eta_calculator.dart';
import '../theme/app_theme.dart';
import 'crowd_indicator.dart';
import 'status_badge.dart';

/// Carte affichant un signalement récent dans le fil d'actualité.
class ReportCard extends StatelessWidget {
  final ReportDetail detail;
  final VoidCallback? onTap;

  const ReportCard({
    super.key,
    required this.detail,
    this.onTap,
  });

  int _parseHexColor(String colorHex) {
    final cleaned = colorHex.replaceFirst('#', '').trim();
    final hex = cleaned.length == 6 ? 'FF$cleaned' : cleaned;
    return int.tryParse(hex, radix: 16) ?? 0xFF1565C0;
  }

  @override
  Widget build(BuildContext context) {
    final report = detail.report;
    final lineColor = Color(_parseHexColor(detail.lineColorHex));

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: lineColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      detail.lineCode,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      detail.stopName,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    EtaCalculator.formatTime(report.createdAt),
                    style: const TextStyle(
                      color: AppTheme.primaryBlue,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                detail.lineName,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 12.5,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  StatusBadge(status: report.status, compact: true),
                  const Spacer(),
                  CrowdIndicator(level: report.crowdLevel, showLabel: false),
                  const SizedBox(width: 8),
                  Text(
                    EtaCalculator.formatElapsed(report.createdAt),
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
