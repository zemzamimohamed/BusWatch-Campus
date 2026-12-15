import 'package:material_ui/material_ui.dart';

import '../data/bus_repository.dart';
import '../models/bus_line.dart';
import '../models/report.dart';
import '../theme/app_theme.dart';
import '../widgets/bus_line_card.dart';
import '../widgets/report_card.dart';
import 'add_report_screen.dart';
import 'line_detail_screen.dart';

/// Écran principal de BusWatch Campus : recherche, lignes de bus et derniers signalements.
class HomeScreen extends StatefulWidget {
  final BusRepository? repository;

  const HomeScreen({super.key, this.repository});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final BusRepository _repository;
  final TextEditingController _searchController = TextEditingController();

  int _currentTab = 0;
  int? _selectedReportLineFilter;
  bool _isLoading = true;
  String? _errorMessage;

  List<LineOverview> _overviews = [];
  List<BusLine> _allLines = [];
  List<ReportDetail> _recentReports = [];

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? BusRepository();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final query = _searchController.text;
      final results = await Future.wait([
        _repository.getLineOverviews(query: query),
        _repository.getAllLines(),
        _repository.getRecentReports(
          limit: 25,
          lineId: _selectedReportLineFilter,
        ),
      ]);

      if (!mounted) return;
      setState(() {
        _overviews = results[0] as List<LineOverview>;
        _allLines = results[1] as List<BusLine>;
        _recentReports = results[2] as List<ReportDetail>;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Impossible de charger les données locales : $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _onSearchChanged(String value) async {
    setState(() {});
    try {
      final overviews = await _repository.getLineOverviews(query: value);
      if (!mounted) return;
      setState(() {
        _overviews = overviews;
      });
    } catch (_) {
      // Conservation de l'état courant en cas d'erreur transitoire de saisie.
    }
  }

  Future<void> _openLineDetail(BusLine line) async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => LineDetailScreen(
          line: line,
          repository: _repository,
        ),
      ),
    );
    if (updated == true) {
      await _loadData();
    }
  }

  Future<void> _openLineDetailById(int lineId) async {
    final line = await _repository.getLineById(lineId);
    if (line == null || !mounted) return;
    await _openLineDetail(line);
  }

  Future<void> _openAddReport({int? preselectedLineId}) async {
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddReportScreen(
          repository: _repository,
          preselectedLineId: preselectedLineId,
        ),
      ),
    );
    if (created == true) {
      await _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? _buildErrorView()
                    : _currentTab == 0
                        ? _buildHomeTab()
                        : _buildReportsTab(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddReport(),
        icon: const Icon(Icons.add_location_alt_rounded),
        label: const Text(
          'Signaler un bus',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTab,
        backgroundColor: Colors.white,
        indicatorColor: AppTheme.lightBlue,
        onDestinationSelected: (index) {
          setState(() => _currentTab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.directions_bus_outlined),
            selectedIcon:
                Icon(Icons.directions_bus_rounded, color: AppTheme.primaryBlue),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_none_rounded),
            selectedIcon:
                Icon(Icons.notifications_rounded, color: AppTheme.primaryBlue),
            label: 'Signalements',
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.darkBlue, AppTheme.primaryBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        18,
        MediaQuery.of(context).padding.top + 14,
        18,
        18,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.directions_bus_filled_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BusWatch Campus',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Suivi collaboratif des bus • Campus Nador',
                      style: TextStyle(
                        color: Color(0xFFDBEAFE),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Actualiser',
                onPressed: _loadData,
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
              ),
            ],
          ),
          if (_currentTab == 0) ...[
            const SizedBox(height: 14),
            TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Rechercher une ligne (L12) ou un arrêt (EST Nador)...',
                hintStyle: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13.5,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppTheme.primaryBlue,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        tooltip: 'Effacer',
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                        icon: const Icon(Icons.close_rounded,
                            color: AppTheme.textSecondary),
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded,
                size: 48, color: Color(0xFFDC2626)),
            const SizedBox(height: 12),
            Text(
              _errorMessage ?? 'Une erreur est survenue.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadData,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeTab() {
    final previewReports = _recentReports.take(4).toList();

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 96),
        children: [
          Row(
            children: [
              const Text(
                'Lignes de bus',
                style: TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.lightBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${_overviews.length}',
                  style: const TextStyle(
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_overviews.isEmpty)
            _buildEmptySearch()
          else
            for (final overview in _overviews) ...[
              BusLineCard(
                overview: overview,
                searchQuery: _searchController.text,
                onTap: () => _openLineDetail(overview.line),
              ),
              const SizedBox(height: 12),
            ],
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Derniers signalements',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _currentTab = 1),
                child: const Text('Voir tout'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (previewReports.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Aucun signalement enregistré pour le moment.',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              ),
            )
          else
            for (final detail in previewReports) ...[
              ReportCard(
                detail: detail,
                onTap: () => _openLineDetailById(detail.report.lineId),
              ),
              const SizedBox(height: 10),
            ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline_rounded,
                    size: 18, color: AppTheme.primaryBlue),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Données de démonstration (Nador) : les trajets et horaires estimés sont indicatifs et basés sur les signalements étudiants.',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11.5,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptySearch() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.search_off_rounded,
                size: 40, color: AppTheme.textSecondary),
            const SizedBox(height: 10),
            const Text(
              'Aucune ligne ni aucun arrêt trouvé',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Essayez un code de ligne (L12, L04) ou un arrêt (EST Nador, Cité Universitaire).',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                _searchController.clear();
                _onSearchChanged('');
              },
              child: const Text('Réinitialiser la recherche'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReportsTab() {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          const Text(
            'Fil des signalements',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Consultez les dernières positions et états signalés par les étudiants.',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Toutes'),
                  selected: _selectedReportLineFilter == null,
                  onSelected: (_) {
                    setState(() => _selectedReportLineFilter = null);
                    _loadData();
                  },
                ),
                const SizedBox(width: 8),
                for (final line in _allLines) ...[
                  FilterChip(
                    label: Text(line.code),
                    selected: _selectedReportLineFilter == line.id,
                    onSelected: (_) {
                      setState(() => _selectedReportLineFilter = line.id);
                      _loadData();
                    },
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (_recentReports.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                  child: Text(
                    'Aucun signalement pour ce filtre.',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              ),
            )
          else
            for (final detail in _recentReports) ...[
              ReportCard(
                detail: detail,
                onTap: () => _openLineDetailById(detail.report.lineId),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}
