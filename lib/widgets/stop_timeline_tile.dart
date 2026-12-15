import 'package:material_ui/material_ui.dart';

import '../services/eta_calculator.dart';
import '../theme/app_theme.dart';

/// Élément de la chronologie verticale des arrêts avec statut et ETA.
class StopTimelineTile extends StatelessWidget {
  final StopEtaInfo info;
  final bool isFirst;
  final bool isLast;

  const StopTimelineTile({
    super.key,
    required this.info,
    required this.isFirst,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final stop = info.stop;
    final status = info.status;

    final Color dotColor;
    final Color lineColor;
    final IconData? dotIcon;

    switch (status) {
      case StopEtaStatus.passed:
        dotColor = const Color(0xFF0D9488);
        lineColor = const Color(0xFF99F6E4);
        dotIcon = Icons.check_rounded;
        break;
      case StopEtaStatus.reported:
        dotColor = AppTheme.primaryBlue;
        lineColor = AppTheme.primaryBlue.withValues(alpha: 0.35);
        dotIcon = Icons.directions_bus_rounded;
        break;
      case StopEtaStatus.upcoming:
        dotColor = const Color(0xFFF59E0B);
        lineColor = AppTheme.borderLight;
        dotIcon = null;
        break;
      case StopEtaStatus.disrupted:
        dotColor = const Color(0xFFDC2626);
        lineColor = const Color(0xFFFECACA);
        dotIcon = Icons.warning_rounded;
        break;
      case StopEtaStatus.noReport:
        dotColor = const Color(0xFF94A3B8);
        lineColor = AppTheme.borderLight;
        dotIcon = null;
        break;
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 38,
            child: Column(
              children: [
                Expanded(
                  child: Container(
                    width: 2.5,
                    color: isFirst ? Colors.transparent : lineColor,
                  ),
                ),
                Container(
                  width: status == StopEtaStatus.reported ? 28 : 20,
                  height: status == StopEtaStatus.reported ? 28 : 20,
                  decoration: BoxDecoration(
                    color: status == StopEtaStatus.upcoming ||
                            status == StopEtaStatus.noReport
                        ? Colors.white
                        : dotColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: dotColor,
                      width: status == StopEtaStatus.reported ? 3 : 2.5,
                    ),
                    boxShadow: status == StopEtaStatus.reported
                        ? [
                            BoxShadow(
                              color: dotColor.withValues(alpha: 0.3),
                              blurRadius: 8,
                              spreadRadius: 2,
                            )
                          ]
                        : null,
                  ),
                  child: dotIcon != null
                      ? Icon(
                          dotIcon,
                          size: status == StopEtaStatus.reported ? 15 : 12,
                          color: Colors.white,
                        )
                      : null,
                ),
                Expanded(
                  child: Container(
                    width: 2.5,
                    color: isLast ? Colors.transparent : lineColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 6),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: status == StopEtaStatus.reported
                    ? AppTheme.lightBlue
                    : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: status == StopEtaStatus.reported
                      ? AppTheme.primaryBlue
                      : AppTheme.borderLight,
                  width: status == StopEtaStatus.reported ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '${stop.stopOrder}. ',
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                stop.name,
                                style: TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontWeight: status == StopEtaStatus.reported
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  fontSize: 14.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _subtitleText(info),
                          style: TextStyle(
                            color: _subtitleColor(status),
                            fontSize: 12.5,
                            fontWeight: status == StopEtaStatus.reported
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  _buildEtaPill(info),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _subtitleText(StopEtaInfo info) {
    switch (info.status) {
      case StopEtaStatus.passed:
        return 'Déjà passé';
      case StopEtaStatus.reported:
        return 'Dernière position signalée';
      case StopEtaStatus.upcoming:
        return '+${info.stop.minsFromPrev} min depuis l\'arrêt précédent';
      case StopEtaStatus.disrupted:
        return 'Service perturbé (Panne signalée)';
      case StopEtaStatus.noReport:
        return info.stop.stopOrder == 1
            ? 'Départ de la ligne'
            : '+${info.stop.minsFromPrev} min inter-arrêt';
    }
  }

  Color _subtitleColor(StopEtaStatus status) {
    switch (status) {
      case StopEtaStatus.passed:
        return const Color(0xFF0D9488);
      case StopEtaStatus.reported:
        return AppTheme.darkBlue;
      case StopEtaStatus.disrupted:
        return const Color(0xFFDC2626);
      default:
        return AppTheme.textSecondary;
    }
  }

  Widget _buildEtaPill(StopEtaInfo info) {
    switch (info.status) {
      case StopEtaStatus.passed:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFCCFBF1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text(
            'Passé',
            style: TextStyle(
              color: Color(0xFF0F766E),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
      case StopEtaStatus.reported:
        final timeStr = info.estimatedTime != null
            ? EtaCalculator.formatTime(info.estimatedTime!)
            : '--:--';
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.primaryBlue,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            timeStr,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
      case StopEtaStatus.upcoming:
        final timeStr = info.estimatedTime != null
            ? EtaCalculator.formatTime(info.estimatedTime!)
            : '--:--';
        final rem = info.minutesRemainingFromNow;
        final remLabel = rem == null
            ? ''
            : (rem <= 0 ? 'Imminent' : 'dans $rem min');
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF3C7),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'ETA $timeStr',
                style: const TextStyle(
                  color: Color(0xFFB45309),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (remLabel.isNotEmpty)
                Text(
                  remLabel,
                  style: const TextStyle(
                    color: Color(0xFF92400E),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        );
      case StopEtaStatus.disrupted:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: const Color(0xFFFEE2E2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text(
            'Perturbé',
            style: TextStyle(
              color: Color(0xFFDC2626),
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
      case StopEtaStatus.noReport:
        return const Text(
          '--:--',
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
          ),
        );
    }
  }
}
