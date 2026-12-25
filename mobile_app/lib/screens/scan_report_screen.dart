import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../l10n/scan_presentation.dart';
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
    final strings = AppStrings.of(context);
    if (date == null) return strings.t('mobile.date_unavailable');

    String two(int value) => value.toString().padLeft(2, '0');

    return '${date.year}-${two(date.month)}-${two(date.day)} '
        '${two(date.hour)}:${two(date.minute)}';
  }

  Widget _imageCard() {
    final strings = AppStrings.of(context);
    final image = _image;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              strings.t('mobile.report_image_heading'),
              style: const TextStyle(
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
                      semanticLabel: strings.t('mobile.report_image_semantic'),
                      errorBuilder: (_, _, _) => Center(
                        child: Text(strings.t('mobile.report_preview_error')),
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
              Text(
                _imageError == null
                    ? strings.t('mobile.report_image_unavailable')
                    : strings.t('mobile.report_image_error'),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: _load,
                child: Text(strings.t('mobile.dashboard_retry')),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _predictionCard(ScanHistoryEntry scan) {
    final strings = AppStrings.of(context);
    final confidence = scan.confidence;

    final status = switch (scan.status) {
      ScanPredictionStatus.healthy => strings.t('mobile.disease_healthy'),
      ScanPredictionStatus.disease => strings.t('mobile.disease_suspected'),
      ScanPredictionStatus.unclassified => strings.t(
        'mobile.report_unclassified',
      ),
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
            Text(
              strings.t('mobile.scan_id', {'id': scan.scanId}),
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 6),
            Text(
              _dateLabel(scan.scanDate),
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 20),

            Text(
              strings.t('mobile.report_assessment'),
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: AppTheme.forest,
              ),
            ),
            const SizedBox(height: 12),

            Text(
              localizedScanLabel(strings, scan),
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

            if (scanTranslationMissing(strings, scan))
              Text(strings.t('mobile.disease_translation_unavailable')),
            const SizedBox(height: 24),

            Text(strings.t('mobile.report_confidence')),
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
              Text(strings.t('mobile.confidence_unavailable')),

            const Divider(height: 32),

            Text(
              strings.t('mobile.report_saved_note'),
              style: const TextStyle(fontSize: 13),
            ),

            const SizedBox(height: 12),

            Text(
              strings.t('mobile.report_safety_note'),
              style: const TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _guidanceCard(ScanReport report) {
    final strings = AppStrings.of(context);
    final recommendation = report.recommendation;
    final className = report.scan.diseaseName;

    if (recommendation == null ||
        className == null ||
        report.scan.status == ScanPredictionStatus.unclassified) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(strings.t('mobile.report_guidance_missing')),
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
    final strings = AppStrings.of(context);
    if (!widget.api.isAuthenticated) {
      return Center(child: Text(strings.t('mobile.sign_in_again')));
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
              label: Text(strings.t('mobile.report_back')),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            strings.t('mobile.report_title'),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppTheme.forest,
            ),
          ),

          const SizedBox(height: 8),

          Text(strings.t('mobile.report_intro')),

          const SizedBox(height: 22),

          if (_reportError != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Icon(Icons.error_outline, size: 40),
                    const SizedBox(height: 14),
                    Text(strings.t('mobile.report_load_error')),
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: _load,
                      child: Text(strings.t('mobile.dashboard_retry')),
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
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  strings.t('mobile.report_current_guidance'),
                  style: const TextStyle(fontSize: 13),
                ),
              ),

            _guidanceCard(report),

            const SizedBox(height: 24),

            OutlinedButton.icon(
              onPressed: widget.onBack,
              icon: const Icon(Icons.history),
              label: Text(strings.t('mobile.report_return')),
            ),

            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }
}
