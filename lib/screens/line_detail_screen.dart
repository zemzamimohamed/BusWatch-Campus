import 'package:material_ui/material_ui.dart';

import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/eta_calculator.dart';
import '../theme/app_theme.dart';
import '../widgets/crowd_indicator.dart';
import '../widgets/report_card.dart';
import '../widgets/status_badge.dart';
import '../widgets/stop_timeline_tile.dart';
import 'add_report_screen.dart';

/// Écran de détail d'une ligne : position du dernier bus, chronologie des arrêts et calcul d'ETA.
class LineDetailScreen extends StatefulWidget {
  final BusLine line;
  final BusRepository? repository;

  const LineDetailScreen({
    super.key,
    required this.line,
    this.repository,
  });

  @override
  State<LineDetailScreen> createState() => _LineDetailScreenState();
}

class _LineDetailScreenState extends State<LineDetailScreen> {
  late final BusRepository _repository;

  bool _isLoading = true;
  bool _hasChanges = false;
  List<BusStop> _stops = [];
  Report? _latestReport;
  LineEtaSummary? _etaSummary;
  List<ReportDetail> _lineReports = [];

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? BusRepository();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    setState(() => _isLoading = true);

    final lineId = widget.line.id!;
    final stops = await _repository.getStopsForLine(lineId);
    final latestReport = await _repository.getLatestReportForLine(lineId);
    final lineReports = await _repository.getReportsForLine(lineId, limit: 8);
    final etaSummary = EtaCalculator.calculate(
      stops: stops,
      latestReport: latestReport,
    );

    if (!mounted) return;
    setState(() {
      _stops = stops;
      _latestReport = latestReport;
      _etaSummary = etaSummary;
      _lineReports = lineReports;
      _isLoading = false;
    });
  }

  Future<void> _openAddReport() async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddReportScreen(
          repository: _repository,
          preselectedLineId: widget.line.id,
        ),
      ),
    );
    if (created == true) {
      _hasChanges = true;
      await _loadDetails();
    }
  }

  @override
  Widget build(BuildContext context) {
    final lineColor = Color(widget.line.colorValue);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pop(_hasChanges);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: lineColor,
          title: Text('Ligne ${widget.line.code}'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Navigator.of(context).pop(_hasChanges),
          ),
          actions: [
            IconButton(
              tooltip: 'Actualiser',
              onPressed: _loadDetails,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                onRefresh: _loadDetails,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  children: [
                    _buildSummaryCard(lineColor),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Text(
                          'Arrêts ordonnés & ETA',
                          style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${_stops.length} arrêts',
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _buildTimeline(),
                    const SizedBox(height: 22),
                    const Text(
                      'Signalements récents sur cette ligne',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (_lineReports.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'Aucun signalement enregistré sur cette ligne.',
                            style: TextStyle(color: AppTheme.textSecondary),
                          ),
                        ),
                      )
                    else
                      for (final detail in _lineReports) ...[
                        ReportCard(detail: detail),
                        const SizedBox(height: 10),
                      ],
                  ],
                ),
              ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _openAddReport,
          backgroundColor: lineColor,
          icon: const Icon(Icons.add_circle_outline_rounded),
          label: Text(
            'Signaler (${widget.line.code})',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard(Color lineColor) {
    final report = _latestReport;
    final summary = _etaSummary;
    final nextEta = summary?.nextStopEta;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: lineColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    widget.line.code,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.line.name,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 15.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Divider(height: 1, color: AppTheme.borderLight),
            const SizedBox(height: 14),
            if (report != null && summary?.reportedStop != null) ...[
              Row(
                children: [
                  StatusBadge(status: report.status),
                  const Spacer(),
                  Text(
                    EtaCalculator.formatElapsed(report.createdAt),
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.lightBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dernier bus signalé : ${summary!.reportedStop!.name} (${EtaCalculator.formatTime(report.createdAt)})',
                      style: const TextStyle(
                        color: AppTheme.darkBlue,
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (report.status == BusStatus.panne)
                      const Text(
                        'Bus immobilisé : le calcul d\'ETA vers les arrêts suivants est suspendu.',
                        style: TextStyle(
                          color: Color(0xFFDC2626),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      )
                    else if (nextEta != null && nextEta.estimatedTime != null)
                      Text(
                        'Prochain arrêt : ${nextEta.stop.name} • ETA ${EtaCalculator.formatTime(nextEta.estimatedTime!)}',
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      )
                    else
                      const Text(
                        'Le bus a atteint le terminus de cette ligne.',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    const SizedBox(height: 8),
                    CrowdIndicator(level: report.crowdLevel),
                  ],
                ),
              ),
            ] else ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Aucun signalement récent sur cette ligne. Publiez un signalement pour calculer automatiquement les ETA.',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTimeline() {
    final stopsEta = _etaSummary?.stopsEta ?? const [];
    if (stopsEta.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        for (var i = 0; i < stopsEta.length; i++)
          StopTimelineTile(
            info: stopsEta[i],
            isFirst: i == 0,
            isLast: i == stopsEta.length - 1,
          ),
      ],
    );
  }
}
