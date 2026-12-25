import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../l10n/disease_localization.dart';
import '../widgets/supported_crops_card.dart';
import '../models/selected_leaf_image.dart';
import '../models/disease_detection_result.dart';
import '../services/api_client.dart';
import '../theme/app_theme.dart';
import '../widgets/plant_care_card.dart';

class DetectScreen extends StatefulWidget {
  final ApiClient api;
  final VoidCallback onSessionExpired;
  final VoidCallback onScanSaved;

  const DetectScreen({
    super.key,
    required this.api,
    required this.onSessionExpired,
    required this.onScanSaved,
  });

  @override
  State<DetectScreen> createState() => _DetectScreenState();
}

class _DetectScreenState extends State<DetectScreen> {
  final ImagePicker _picker = ImagePicker();

  SelectedLeafImage? _selected;
  bool _busy = false;
  bool _analyzing = false;
  bool _submitted = false;
  DiseaseDetectionResult? _result;
  String? _message;

  @override
  void initState() {
    super.initState();

    if (Platform.isAndroid) {
      _clearInterruptedSelection();
    }
  }

  Future<void> _clearInterruptedSelection() async {
    setState(() => _busy = true);

    try {
      final lost = await _picker.retrieveLostData();

      if (!mounted) return;

      if (!lost.isEmpty) {
        setState(() {
          _message =
              'Previous selection was interrupted. Select the image again.';
        });
      }
    } on Exception {
      if (mounted) {
        setState(() {
          _message = 'Please select your plant image again.';
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pick(ImageSource source) async {
    if (_busy) return;

    setState(() {
      _busy = true;
    });

    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 90,
      );

      if (file == null || !mounted) return;

      final size = await file.length();

      if (size > SelectedLeafImage.maxBytes) {
        throw const FormatException('Image exceeds the 10 MB limit.');
      }

      final bytes = await file.readAsBytes();
      final image = SelectedLeafImage.fromBytes(bytes);

      if (!mounted) return;

      setState(() {
        _selected = image;
        _result = null;
        _submitted = false;
        _message = null;
      });
    } on FormatException catch (error) {
      if (!mounted) return;

      setState(() {
        _selected = null;
        _result = null;
        _submitted = false;
        _message = error.message;
      });
    } on Exception {
      if (!mounted) return;

      setState(() {
        _selected = null;
        _result = null;
        _submitted = false;
        _message = 'Unable to select the image. Check permissions.';
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _analyze() async {
    final image = _selected;

    if (_busy || _submitted || image == null) return;

    setState(() {
      _busy = true;
      _analyzing = true;
      _submitted = true;
      _result = null;
      _message = null;
    });

    try {
      final result = await widget.api.detectImage(image);

      if (!mounted) return;

      setState(() {
        _result = result;
      });

      widget.onScanSaved();
    } on ApiException catch (error) {
      if (!mounted) return;

      if (error.statusCode == 401 && !widget.api.isAuthenticated) {
        widget.onSessionExpired();
        return;
      }

      setState(() {
        _message = error.statusCode == 400 || error.statusCode == 413
            ? '${error.message} Select another image.'
            : '${error.message} Check your saved scans before resubmitting.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _analyzing = false;
        });
      }
    }
  }

  String _localizedMessage(AppStrings strings, String message) {
    if (strings.language == 'en') return message;
    if (message.endsWith(' Check your saved scans before resubmitting.')) {
      return strings.t('mobile.disease_unconfirmed_upload');
    }
    if (message.endsWith(' Select another image.')) {
      return strings.t('mobile.disease_invalid_upload');
    }
    return switch (message) {
      'Previous selection was interrupted. Select the image again.' =>
        strings.t('mobile.disease_interrupted'),
      'Please select your plant image again.' => strings.t(
        'mobile.disease_select_again',
      ),
      'Image exceeds the 10 MB limit.' ||
      'Image exceeds 10 MB limit.' => strings.t('mobile.disease_too_large'),
      'Image is empty.' => strings.t('mobile.disease_image_empty'),
      'Select a JPEG or PNG image.' => strings.t('mobile.disease_image_type'),
      'Unable to select the image. Check permissions.' => strings.t(
        'mobile.disease_permission',
      ),
      _ => strings.t('mobile.disease_select_again'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final selected = _selected;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          strings.t('mobile.disease_detect_heading'),
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: AppTheme.forest,
          ),
        ),
        const SizedBox(height: 8),
        Text(strings.t('mobile.disease_detect_intro')),
        const SizedBox(height: 12),
        const SupportedCropsCard(),
        const SizedBox(height: 8),
        Text(
          strings.t('mobile.disease_crop_limit'),
          style: const TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 22),
        Container(
          height: 280,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xFFE5F0E4),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFD0E2D0)),
          ),
          child: selected == null
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.eco_outlined,
                      size: 70,
                      color: AppTheme.green,
                    ),
                    const SizedBox(height: 15),
                    Text(strings.t('mobile.disease_no_image')),
                  ],
                )
              : Image.memory(
                  selected.bytes,
                  fit: BoxFit.contain,
                  cacheWidth: 1200,
                  errorBuilder: (context, error, stackTrace) {
                    return Center(
                      child: Text(
                        strings.t('mobile.disease_image_unavailable'),
                      ),
                    );
                  },
                ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: _busy ? null : () => _pick(ImageSource.camera),
                icon: const Icon(Icons.camera_alt_outlined),
                label: Text(strings.t('mobile.disease_camera')),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy ? null : () => _pick(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(strings.t('mobile.disease_gallery')),
              ),
            ),
          ],
        ),
        if (selected != null) ...[
          const SizedBox(height: 12),
          Text(
            '${selected.contentType} - '
            '${(selected.bytes.length / 1024).toStringAsFixed(1)} KB',
            textAlign: TextAlign.center,
          ),
          TextButton(
            onPressed: _busy
                ? null
                : () => setState(() {
                    _selected = null;
                    _result = null;
                    _submitted = false;
                    _message = null;
                  }),
            child: Text(strings.t('mobile.disease_remove_image')),
          ),
        ],
        if (_busy)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (_message != null)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              _localizedMessage(strings, _message!),
              textAlign: TextAlign.center,
            ),
          ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _busy || selected == null || _submitted ? null : _analyze,
          icon: const Icon(Icons.analytics_outlined),
          label: Text(
            _analyzing
                ? strings.t('mobile.disease_analyzing')
                : _result != null
                ? strings.t('mobile.disease_scan_saved')
                : _submitted
                ? strings.t('mobile.disease_select_another')
                : strings.t('mobile.disease_analyze'),
          ),
        ),
        if (_analyzing)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              strings.t('mobile.disease_ai_wait'),
              textAlign: TextAlign.center,
            ),
          ),
        if (_result != null) ...[
          const SizedBox(height: 20),
          _DetectionResultCard(result: _result!),
          const SizedBox(height: 16),
          PlantCareCard(result: _result!),
        ],
      ],
    );
  }
}

class _DetectionResultCard extends StatelessWidget {
  final DiseaseDetectionResult result;

  const _DetectionResultCard({required this.result});

  List<Widget> _alternatives(
    AppStrings strings,
    DiseaseLocalization localization,
  ) {
    final widgets = <Widget>[];

    for (final item in result.topPredictions.take(3)) {
      final crop = item['crop'];
      final disease = item['disease'];
      final confidence = item['confidence'];

      if (crop is! String ||
          crop.trim().isEmpty ||
          disease is! String ||
          disease.trim().isEmpty ||
          confidence is! num ||
          !confidence.isFinite ||
          confidence < 0 ||
          confidence > 100) {
        continue;
      }

      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  localization.label(
                    item['class_name'] is String
                        ? item['class_name'] as String
                        : null,
                    '$crop - $disease',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text('${confidence.toStringAsFixed(2)}%'),
            ],
          ),
        ),
      );
    }

    if (widgets.isEmpty) {
      widgets.add(Text(strings.t('mobile.disease_alternatives_unavailable')));
    }

    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final localization = DiseaseLocalization(strings.language);
    final isHealthy = result.disease.trim().toLowerCase() == 'healthy';
    final missingTranslation =
        localization.isNativeLanguage &&
        (localization.entry(result.diseaseName) == null ||
            result.topPredictions
                .take(3)
                .any(
                  (item) =>
                      item['class_name'] is! String ||
                      localization.entry(item['class_name'] as String) == null,
                ));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.check_circle_outline, color: AppTheme.green),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.t('mobile.disease_scan_id_saved', {
                      'id': result.scanId,
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              strings.t('mobile.disease_assessment'),
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppTheme.forest,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              localization.label(result.diseaseName, result.prediction),
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppTheme.forest,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isHealthy
                  ? strings.t('mobile.disease_healthy')
                  : strings.t('mobile.disease_suspected'),
            ),
            const SizedBox(height: 24),
            Text(strings.t('mobile.disease_confidence')),
            const SizedBox(height: 6),
            Text(
              '${result.confidence.toStringAsFixed(2)}%',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppTheme.green,
              ),
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: result.confidence / 100,
              minHeight: 8,
              color: AppTheme.green,
            ),
            const SizedBox(height: 24),
            Text(
              strings.t('mobile.disease_top'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ..._alternatives(strings, localization),
            if (missingTranslation)
              Text(strings.t('mobile.disease_translation_unavailable')),
            const Divider(height: 28),
            Text(
              strings.t('mobile.disease_ai_note'),
              style: const TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
