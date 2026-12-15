import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/bus_stop.dart';
import '../models/report.dart';
import '../services/anti_spam_service.dart';
import '../theme/app_theme.dart';
import '../widgets/status_badge.dart';

/// Formulaire de signalement rapide : ligne, arrêt, état et niveau d'affluence (1–3),
/// protégé par un contrôle anti-spam de 2 minutes par ligne.
class AddReportScreen extends StatefulWidget {
  final BusRepository? repository;
  final int? preselectedLineId;

  const AddReportScreen({
    super.key,
    this.repository,
    this.preselectedLineId,
  });

  @override
  State<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends State<AddReportScreen> {
  late final BusRepository _repository;

  bool _isLoading = true;
  bool _isSubmitting = false;

  List<BusLine> _lines = [];
  List<BusStop> _stops = [];

  int? _selectedLineId;
  int? _selectedStopId;
  BusStatus _selectedStatus = BusStatus.passage;
  int _selectedCrowdLevel = 2;

  int _antiSpamRemainingSeconds = 0;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? BusRepository();
    _loadInitialData();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final lines = await _repository.getAllLines();
    if (!mounted) return;

    if (lines.isEmpty) {
      setState(() {
        _lines = [];
        _isLoading = false;
      });
      return;
    }

    final initialLine = lines.firstWhere(
      (l) => l.id == widget.preselectedLineId,
      orElse: () => lines.first,
    );

    _lines = lines;
    _selectedLineId = initialLine.id;
    await _loadStopsAndAntiSpam(initialLine.id!);

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadStopsAndAntiSpam(int lineId) async {
    final stops = await _repository.getStopsForLine(lineId);
    final check = await _repository.checkAntiSpam(lineId);

    if (!mounted) return;
    setState(() {
      _stops = stops;
      _selectedStopId = stops.isNotEmpty ? stops.first.id : null;
      _antiSpamRemainingSeconds = check.remainingSeconds;
    });
    _startCooldownTimerIfNeeded();
  }

  void _startCooldownTimerIfNeeded() {
    _cooldownTimer?.cancel();
    if (_antiSpamRemainingSeconds <= 0) return;

    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_antiSpamRemainingSeconds <= 1) {
        timer.cancel();
        setState(() => _antiSpamRemainingSeconds = 0);
      } else {
        setState(() => _antiSpamRemainingSeconds--);
      }
    });
  }

  String _formatRemaining(int totalSeconds) {
    final mins = totalSeconds ~/ 60;
    final secs = totalSeconds % 60;
    if (mins > 0) {
      return '$mins min ${secs.toString().padLeft(2, '0')} s';
    }
    return '$secs s';
  }

  Future<void> _submitReport() async {
    if (_selectedLineId == null || _selectedStopId == null) return;

    setState(() => _isSubmitting = true);
    try {
      await _repository.addReport(
        lineId: _selectedLineId!,
        stopId: _selectedStopId!,
        status: _selectedStatus,
        crowdLevel: _selectedCrowdLevel,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Signalement enregistré ! Les heures estimées (ETA) ont été mises à jour.'),
          backgroundColor: Color(0xFF15803D),
        ),
      );
      Navigator.of(context).pop(true);
    } on AntiSpamException catch (e) {
      if (!mounted) return;
      setState(() {
        _antiSpamRemainingSeconds = e.remainingSeconds;
      });
      _startCooldownTimerIfNeeded();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.userMessage),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l\'enregistrement : $e'),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBlocked = _antiSpamRemainingSeconds > 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau signalement'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _lines.isEmpty
              ? const Center(
                  child: Text('Aucune ligne disponible dans la base.'),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppTheme.lightBlue,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.bolt_rounded,
                              color: AppTheme.primaryBlue, size: 22),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Signalez la position d\'un bus en 4 choix rapides pour aider les autres étudiants du campus.',
                              style: TextStyle(
                                color: AppTheme.darkBlue,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isBlocked) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFFCA5A5)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.timer_off_rounded,
                                color: Color(0xFFDC2626)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Protection anti-spam (2 min) active sur cette ligne. Prochain signalement possible dans ${_formatRemaining(_antiSpamRemainingSeconds)}.',
                                style: const TextStyle(
                                  color: Color(0xFF991B1B),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    _buildSectionLabel('1. Ligne de bus'),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      initialValue: _selectedLineId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.directions_bus_rounded,
                            color: AppTheme.primaryBlue),
                      ),
                      items: _lines
                          .map(
                            (line) => DropdownMenuItem<int>(
                              value: line.id,
                              child: Text(
                                '${line.code} — ${line.name}',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) async {
                        if (value == null) return;
                        setState(() => _selectedLineId = value);
                        await _loadStopsAndAntiSpam(value);
                      },
                    ),
                    const SizedBox(height: 18),
                    _buildSectionLabel('2. Arrêt où le bus est observé'),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      key: ValueKey(_selectedLineId),
                      initialValue: _selectedStopId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.place_rounded,
                            color: AppTheme.primaryBlue),
                      ),
                      items: _stops
                          .map(
                            (stop) => DropdownMenuItem<int>(
                              value: stop.id,
                              child: Text('${stop.stopOrder}. ${stop.name}'),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() => _selectedStopId = value);
                      },
                    ),
                    const SizedBox(height: 20),
                    _buildSectionLabel('3. État du bus'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: BusStatus.values.map((status) {
                        final selected = _selectedStatus == status;
                        final color = StatusBadge.colorFor(status);
                        return ChoiceChip(
                          selected: selected,
                          showCheckmark: false,
                          avatar: Icon(
                            StatusBadge.iconFor(status),
                            size: 18,
                            color: selected ? Colors.white : color,
                          ),
                          label: Text(
                            status.label,
                            style: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : AppTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          selectedColor: color,
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: selected ? color : AppTheme.borderLight,
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          onSelected: (_) {
                            setState(() => _selectedStatus = status);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                    _buildSectionLabel('4. Niveau d\'affluence'),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _buildCrowdChip(1, '1 • Faible', const Color(0xFF16A34A)),
                        const SizedBox(width: 8),
                        _buildCrowdChip(
                            2, '2 • Moyenne', const Color(0xFFD97706)),
                        const SizedBox(width: 8),
                        _buildCrowdChip(3, '3 • Élevée', const Color(0xFFDC2626)),
                      ],
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        onPressed:
                            (_isSubmitting || isBlocked) ? null : _submitReport,
                        icon: _isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.send_rounded),
                        label: Text(
                          isBlocked
                              ? 'Bloqué (${_formatRemaining(_antiSpamRemainingSeconds)})'
                              : 'Publier le signalement',
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                  ),
                ),
    );
  }

  Widget _buildSectionLabel(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppTheme.textPrimary,
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _buildCrowdChip(int level, String label, Color color) {
    final selected = _selectedCrowdLevel == level;
    return Expanded(
      child: ChoiceChip(
        label: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : AppTheme.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
        ),
        selected: selected,
        showCheckmark: false,
        selectedColor: color,
        backgroundColor: Colors.white,
        side: BorderSide(color: selected ? color : AppTheme.borderLight),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        onSelected: (_) {
          setState(() => _selectedCrowdLevel = level);
        },
      ),
    );
  }
}
