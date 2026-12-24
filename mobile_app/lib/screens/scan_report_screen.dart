import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/scan_history.dart';
import '../models/scan_report.dart';
import '../services/api_client.dart';
import '../theme/app_theme.dart';
import '../widgets/plant_care_card.dart';

class ScanReportScreen extends StatefulWidget {
  final ApiClient api;
  final int scanId;
  final VoidCallback onBack;
  final VoidCallback onSessionExpired;

  const ScanReportScreen({
    super.key,
    required this.api,
    required this.scanId,
    required this.onBack,
    required this.onSessionExpired,
  });

  @override
  State<ScanReportScreen> createState() => _ScanReportScreenState();
}

class _ScanReportScreenState extends State<ScanReportScreen> {
  ScanReport? _report;

  ResizeImage? _image;

  String? _reportError;
  String? _imageError;

  bool _loadingImage = false;

  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _requestId++;
    _releaseImage();
    super.dispose();
  }

  void _releaseImage() {
    final image = _image;
    _image = null;

    if (image != null) {
      unawaited(image.evict());
    }
  }

  bool _acceptResponse(int requestId) {
    if (!mounted || requestId != _requestId) {
      return false;
    }

    if (!widget.api.isAuthenticated) {
      widget.onSessionExpired();
      return false;
    }

    return true;
  }

  Future<void> _load() async {
    final requestId = ++_requestId;

    setState(() {
      _releaseImage();
      _report = null;
      _reportError = null;
      _imageError = null;
      _loadingImage = false;
    });

    try {
      final report = await widget.api.getScanReport(widget.scanId);

      if (!_acceptResponse(requestId)) return;

      setState(() {
        _report = report;
        _loadingImage = true;
      });
    } on Exception {
      if (!_acceptResponse(requestId)) return;

      setState(() {
        _reportError = 'Unable to load the saved scan report.';
      });

      return;
    }

    try {
      final image = await widget.api.getScanImage(widget.scanId);

      if (!_acceptResponse(requestId)) return;

      final provider = ResizeImage(
        MemoryImage(image.bytes),
        width: 1200,
        height: 1200,
        policy: ResizeImagePolicy.fit,
      );

      setState(() {
        _image = provider;
        _loadingImage = false;
      });
    } on Exception {
      if (!_acceptResponse(requestId)) return;

      setState(() {
        _imageError = 'The original scan image is unavailable.';
        _loadingImage = false;
      });
    }
  }

  String _dateLabel(DateTime? date) {
    if (date == null) return 'Date unavailable';

    String two(int value) => value.toString().padLeft(2, '0');

    return '${date.year}-${two(date.month)}-${two(date.day)} '
        '${two(date.hour)}:${two(date.minute)}';
  }

  Widget _imageCard() {
    final image = _image;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Original leaf image',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppTheme.forest,
              ),
            ),
            const SizedBox(height: 14),

            if (_loadingImage)
              const SizedBox(
                height: 180,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (image != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: double.infinity,
                  color: const Color(0xFFEFF5EE),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: Image(
                      image: image,
                      fit: BoxFit.contain,
                      semanticLabel: 'Original saved plant leaf',
                      errorBuilder: (_, _, _) => const Center(
                        child: Text('Image preview unavailable.'),
                      ),
                    ),
                  ),
                ),
              )
            else ...[
              const Icon(
                Icons.broken_image_outlined,
                size: 42,
                color: AppTheme.green,
              ),
              const SizedBox(height: 10),
              Text(_imageError ?? 'Image unavailable.'),
              const SizedBox(height: 10),
              OutlinedButton(onPressed: _load, child: const Text('Try again')),
            ],
          ],
        ),
      ),
    );
  }

  Widget _predictionCard(ScanHistoryEntry scan) {
    final confidence = scan.confidence;

    final status = switch (scan.status) {
      ScanPredictionStatus.healthy => 'Model predicts healthy',
      ScanPredictionStatus.disease => 'Suspected disease or pest',
      ScanPredictionStatus.unclassified => 'Unclassified historical scan',
    };

    final color = switch (scan.status) {
      ScanPredictionStatus.healthy => AppTheme.green,
      ScanPredictionStatus.disease => const Color(0xFFB36B16),
      ScanPredictionStatus.unclassified => const Color(0xFF647067),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Scan #${scan.scanId}', style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 6),
            Text(
              _dateLabel(scan.scanDate),
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 20),

            const Text(
              'Saved AI assessment',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppTheme.forest,
              ),
            ),
            const SizedBox(height: 12),

            Text(
              scan.displayName,
              style: const TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: AppTheme.forest,
              ),
            ),
            const SizedBox(height: 8),

            Text(
              status,
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),

            const SizedBox(height: 24),

            const Text('Stored model confidence'),
            const SizedBox(height: 10),

            if (confidence != null) ...[
              Text(
                '${confidence.toStringAsFixed(2)}%',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.green,
                ),
              ),
              const SizedBox(height: 12),

              LinearProgressIndicator(
                value: confidence / 100,
                color: AppTheme.green,
                backgroundColor: const Color(0xFFE5F0E4),
              ),
            ] else
              const Text('Confidence unavailable'),

            const Divider(height: 32),

            const Text(
              'This is the original saved prediction. '
              'AI inference has not been repeated.',
              style: TextStyle(fontSize: 13),
            ),

            const SizedBox(height: 12),

            const Text(
              'Model confidence is not diagnostic accuracy. '
              'Consult a qualified agricultural adviser '
              'for confirmation.',
              style: TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _guidanceCard(ScanReport report) {
    final recommendation = report.recommendation;
    final className = report.scan.diseaseName;

    if (recommendation == null ||
        className == null ||
        report.scan.status == ScanPredictionStatus.unclassified) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'Plant care recommendations are unavailable '
            'for this historical record. '
            'Consult a qualified agricultural adviser.',
          ),
        ),
      );
    }

    return PlantCareCard.saved(
      recommendation: recommendation,
      className: className,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.api.isAuthenticated) {
      return const Center(child: Text('Please sign in again.'));
    }

    final report = _report;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          widget.onBack();
        }
      },
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: widget.onBack,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Back to History'),
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Plant Health Report',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.forest,
            ),
          ),

          const SizedBox(height: 8),

          const Text('Review your previously saved plant scan.'),

          const SizedBox(height: 22),

          if (_reportError != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(Icons.error_outline, size: 40),
                    const SizedBox(height: 14),
                    Text(_reportError!),
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: _load,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            )
          else if (report == null)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            _imageCard(),

            const SizedBox(height: 16),

            _predictionCard(report.scan),

            const SizedBox(height: 16),

            if (report.recommendation != null)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                  'Guidance is retrieved from the current '
                  'knowledge base, not a historical '
                  'treatment snapshot.',
                  style: TextStyle(fontSize: 13),
                ),
              ),

            _guidanceCard(report),

            const SizedBox(height: 24),

            OutlinedButton.icon(
              onPressed: widget.onBack,
              icon: const Icon(Icons.history),
              label: const Text('Return to Scan History'),
            ),

            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }
}
