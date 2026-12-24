import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/dashboard_statistics.dart';
import '../services/api_client.dart';
import '../theme/app_theme.dart';

class DashboardScreen extends StatefulWidget {
  final ApiClient api;
  final String fullName;
  final VoidCallback onSessionExpired;

  const DashboardScreen({
    super.key,
    required this.api,
    required this.fullName,
    required this.onSessionExpired,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DashboardStatistics? _statistics;

  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_loading) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await widget.api.getStatistics();

      if (!mounted) return;

      setState(() => _statistics = data);
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401) {
        widget.onSessionExpired();
        return;
      }

      setState(() {
        _statistics = null;
        _error = error.message;
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDDE8DC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 26),
          const SizedBox(height: 14),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF52665A)),
          ),
        ],
      ),
    );
  }

  Widget _chart(List<DailyScanActivity> days) {
    final maximum = days.fold<int>(
      1,
      (current, day) => math.max(current, day.count),
    );

    final weeklyTotal = days.fold<int>(0, (total, day) => total + day.count);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDDE8DC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Scan activity',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.forest,
            ),
          ),
          const SizedBox(height: 4),
          Text('Last 7 days - $weeklyTotal scans'),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: days.map((day) {
              return Expanded(
                child: Semantics(
                  label: '${day.date}: ${day.count} scans',
                  child: Column(
                    children: [
                      Text(
                        '${day.count}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.green,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 100,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            heightFactor: day.count / maximum,
                            widthFactor: 0.52,
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppTheme.green,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      const SizedBox(height: 8),
                      Text(
                        day.date.substring(5).replaceAll('-', '/'),
                        style: const TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _content(DashboardStatistics data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppTheme.forest, Color(0xFF367D46)],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.eco_rounded, color: Colors.white, size: 36),
              const SizedBox(height: 18),
              const Text(
                'Total scans',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              Text(
                '${data.totalScans}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'All saved plant health scans',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth < 280
                ? constraints.maxWidth
                : (constraints.maxWidth - 12) / 2;

            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(
                  width: width,
                  child: _statCard(
                    'Healthy predictions',
                    '${data.healthyPredictions}',
                    Icons.eco_outlined,
                    AppTheme.green,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _statCard(
                    'Disease predictions',
                    '${data.diseasePredictions}',
                    Icons.warning_amber_rounded,
                    const Color(0xFF9A5B18),
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _statCard(
                    'Average confidence',
                    data.averageConfidence == null
                        ? '--'
                        : '${data.averageConfidence!.toStringAsFixed(2)}%',
                    Icons.analytics_outlined,
                    AppTheme.green,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: _statCard(
                    'Unclassified scans',
                    '${data.unclassifiedScans}',
                    Icons.help_outline,
                    const Color(0xFF607466),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
        _chart(data.dailyActivity),
        const SizedBox(height: 16),
        if (data.totalScans == 0)
          const Text('No saved scans yet.', textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(
          'Confidence is based on '
          '${data.confidenceSampleCount} predictions. '
          'It is not model accuracy or a confirmed diagnosis.',
          style: const TextStyle(fontSize: 12, color: Color(0xFF607466)),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Farmer dashboard',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.green,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Welcome, ${widget.fullName}',
            style: const TextStyle(
              color: AppTheme.forest,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 22),
          if (_loading)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Column(
              children: [
                Text(_error!),
                const SizedBox(height: 16),
                FilledButton(onPressed: _load, child: const Text('Try again')),
              ],
            )
          else if (_statistics != null)
            _content(_statistics!),
        ],
      ),
    );
  }
}
