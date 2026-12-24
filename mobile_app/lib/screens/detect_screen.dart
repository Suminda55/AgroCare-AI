import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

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

  @override
  Widget build(BuildContext context) {
    final selected = _selected;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Plant disease detection',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
            color: AppTheme.forest,
          ),
        ),
        const SizedBox(height: 8),
        const Text('Capture or choose a clear photograph of a plant leaf.'),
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
              ? const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.eco_outlined, size: 70, color: AppTheme.green),
                    SizedBox(height: 15),
                    Text('No image selected'),
                  ],
                )
              : Image.memory(
                  selected.bytes,
                  fit: BoxFit.contain,
                  cacheWidth: 1200,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Text('Unable to display this image.'),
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
                label: const Text('Camera'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _busy ? null : () => _pick(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Gallery'),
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
            child: const Text('Remove image'),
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
            child: Text(_message!, textAlign: TextAlign.center),
          ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _busy || selected == null || _submitted ? null : _analyze,
          icon: const Icon(Icons.analytics_outlined),
          label: Text(
            _analyzing
                ? 'Analyzing leaf...'
                : _result != null
                ? 'Scan saved'
                : _submitted
                ? 'Select another image'
                : 'Analyze leaf',
          ),
        ),
        if (_analyzing)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              'AI is analyzing your plant image. Please wait.',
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

  List<Widget> _alternatives() {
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
              Expanded(child: Text('$crop - $disease')),
              const SizedBox(width: 12),
              Text('${confidence.toStringAsFixed(2)}%'),
            ],
          ),
        ),
      );
    }

    if (widgets.isEmpty) {
      widgets.add(const Text('Alternative predictions unavailable.'));
    }

    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    final isHealthy = result.disease.trim().toLowerCase() == 'healthy';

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
                Expanded(child: Text('Scan #${result.scanId} saved')),
              ],
            ),
            const SizedBox(height: 18),
            const Text(
              'AI assessment',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppTheme.forest,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              result.prediction,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: AppTheme.forest,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isHealthy
                  ? 'Model predicts healthy'
                  : 'Suspected disease or pest',
            ),
            const SizedBox(height: 24),
            const Text('Model confidence'),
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
            const Text(
              'Top predictions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ..._alternatives(),
            const Divider(height: 28),
            const Text(
              'This is an AI prediction, not a confirmed diagnosis. '
              'Model confidence is not diagnostic accuracy. '
              'Consult an agricultural adviser for confirmation.',
              style: TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
