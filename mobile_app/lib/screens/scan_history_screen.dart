import 'package:material_ui/material_ui.dart';

import '../models/scan_history.dart';
import '../services/api_client.dart';
import '../theme/app_theme.dart';
import 'scan_report_screen.dart';

class ScanHistoryScreen extends StatefulWidget {
  final ApiClient api;
  final VoidCallback onSessionExpired;
  final bool active;
  final int revision;

  const ScanHistoryScreen({
    super.key,
    required this.api,
    required this.onSessionExpired,
    required this.active,
    required this.revision,
  });

  @override
  State<ScanHistoryScreen> createState() => _ScanHistoryScreenState();
}

class _ScanHistoryScreenState extends State<ScanHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  ScanPredictionFilter _filter = ScanPredictionFilter.all;

  ScanHistoryPage? _data;
  String _appliedQuery = '';
  String? _error;

  int _pageSize = 10;
  int _requestedPage = 1;
  int _requestId = 0;

  int? _selectedReportId;

  bool _loading = false;

  @override
  void initState() {
    super.initState();

    if (widget.active) {
      _load();
    }
  }

  @override
  void didUpdateWidget(covariant ScanHistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!widget.active ||
        widget.revision != oldWidget.revision ||
        !identical(widget.api, oldWidget.api)) {
      _selectedReportId = null;
    }

    if (widget.active &&
        (!oldWidget.active ||
            widget.revision != oldWidget.revision ||
            !identical(widget.api, oldWidget.api))) {
      _load();
    }
  }

  @override
  void dispose() {
    _requestId++;
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load({int page = 1}) async {
    final requestId = ++_requestId;

    setState(() {
      _loading = true;
      _error = null;
      _data = null;
      _requestedPage = page;
    });

    try {
      final result = await widget.api.searchScans(
        query: _appliedQuery,
        filter: _filter,
        page: page,
        pageSize: _pageSize,
      );

      if (!mounted || requestId != _requestId) return;

      setState(() {
        _data = result;
      });
    } on ApiException catch (error) {
      if (!mounted || requestId != _requestId) return;

      if (!widget.api.isAuthenticated) {
        widget.onSessionExpired();
        return;
      }

      setState(() {
        _error = error.message;
      });
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  void _search({ScanPredictionFilter? filter}) {
    if (_loading) return;

    FocusScope.of(context).unfocus();

    _appliedQuery = _searchController.text.trim();

    if (filter != null) {
      _filter = filter;
    }

    _load();
  }

  void _clear() {
    if (_loading) return;

    _searchController.clear();
    _appliedQuery = '';
    _filter = ScanPredictionFilter.all;

    FocusScope.of(context).unfocus();

    _load();
  }

  String _filterLabel(ScanPredictionFilter filter) {
    return switch (filter) {
      ScanPredictionFilter.all => 'All',
      ScanPredictionFilter.healthy => 'Healthy',
      ScanPredictionFilter.disease => 'Disease',
      ScanPredictionFilter.unclassified => 'Unclassified',
    };
  }

  String _dateLabel(DateTime? date) {
    if (date == null) return 'Date unavailable';

    String two(int value) => value.toString().padLeft(2, '0');

    return '${date.year}-${two(date.month)}-${two(date.day)} '
        '${two(date.hour)}:${two(date.minute)}';
  }

  void _openReport(int scanId) {
    if (!widget.api.isAuthenticated) {
      widget.onSessionExpired();
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _selectedReportId = scanId;
    });
  }

  Widget _scanCard(ScanHistoryEntry scan) {
    final color = switch (scan.status) {
      ScanPredictionStatus.healthy => AppTheme.green,
      ScanPredictionStatus.disease => const Color(0xFFB36B16),
      ScanPredictionStatus.unclassified => const Color(0xFF647067),
    };

    final status = switch (scan.status) {
      ScanPredictionStatus.healthy => 'Model predicts healthy',
      ScanPredictionStatus.disease => 'Suspected condition',
      ScanPredictionStatus.unclassified => 'Unclassified',
    };

    final icon = switch (scan.status) {
      ScanPredictionStatus.healthy => Icons.eco_outlined,
      ScanPredictionStatus.disease => Icons.warning_amber_outlined,
      ScanPredictionStatus.unclassified => Icons.help_outline,
    };

    final confidence = scan.confidence;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5F0E4),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: color, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Scan #${scan.scanId}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        scan.displayName,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.forest,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(status, style: TextStyle(color: color)),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 25),
            Wrap(
              spacing: 18,
              runSpacing: 8,
              children: [
                Text(
                  _dateLabel(scan.scanDate),
                  style: const TextStyle(fontSize: 13),
                ),
                Text(
                  confidence == null
                      ? 'Confidence unavailable'
                      : 'Confidence: ${confidence.toStringAsFixed(2)}%',
                  style: TextStyle(
                    fontSize: 13,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _openReport(scan.scanId),
                icon: const Icon(Icons.description_outlined),
                label: const Text('View Report'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reportId = _selectedReportId;

    if (reportId != null && widget.active) {
      return ScanReportScreen(
        key: ValueKey(reportId),
        api: widget.api,
        scanId: reportId,
        onSessionExpired: widget.onSessionExpired,
        onBack: () {
          setState(() {
            _selectedReportId = null;
          });
        },
      );
    }

    final data = _data;

    return RefreshIndicator(
      onRefresh: () => _load(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Scan History',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.forest,
            ),
          ),
          const SizedBox(height: 8),
          const Text('Review and search your saved plant scans.'),
          const SizedBox(height: 22),

          TextField(
            controller: _searchController,
            enabled: !_loading,
            maxLength: 80,
            textInputAction: TextInputAction.search,
            onSubmitted: (_) => _search(),
            decoration: const InputDecoration(
              labelText: 'Crop, disease or scan ID',
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(),
              counterText: '',
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _loading ? null : () => _search(),
                  icon: const Icon(Icons.search),
                  label: const Text('Search'),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: _loading ? null : _clear,
                child: const Text('Clear'),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final filter in ScanPredictionFilter.values)
                ChoiceChip(
                  label: Text(_filterLabel(filter)),
                  selected: _filter == filter,
                  onSelected: _loading ? null : (_) => _search(filter: filter),
                ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              const Expanded(child: Text('Results per page')),
              DropdownButton<int>(
                value: _pageSize,
                items: [
                  for (final size in [2, 5, 10, 20, 50])
                    DropdownMenuItem(value: size, child: Text('$size')),
                ],
                onChanged: _loading
                    ? null
                    : (value) {
                        if (value == null) return;

                        _pageSize = value;
                        _load();
                      },
              ),
            ],
          ),

          const SizedBox(height: 16),

          if (_loading)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Center(child: CircularProgressIndicator()),
            ),

          if (_error != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(_error!),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => _load(page: _requestedPage),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            ),

          if (data != null) ...[
            Text(
              '${data.totalCount} matching scans',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppTheme.forest,
              ),
            ),

            const SizedBox(height: 12),

            if (data.scans.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 35),
                child: Center(child: Text('No matching scans found.')),
              ),

            for (final scan in data.scans) _scanCard(scan),

            const SizedBox(height: 12),

            Row(
              children: [
                OutlinedButton(
                  onPressed: data.hasPrevious
                      ? () => _load(page: data.page - 1)
                      : null,
                  child: const Text('Prev'),
                ),
                Expanded(
                  child: Text(
                    data.totalPages == 0
                        ? 'No pages'
                        : 'Page ${data.page} of ${data.totalPages}',
                    textAlign: TextAlign.center,
                  ),
                ),
                OutlinedButton(
                  onPressed: data.hasNext
                      ? () => _load(page: data.page + 1)
                      : null,
                  child: const Text('Next'),
                ),
              ],
            ),

            const SizedBox(height: 20),

            const Text(
              'Saved predictions are not confirmed diagnoses.',
              style: TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
