class DiseaseDetectionResult {
  final int scanId;
  final String prediction;
  final String modelId;
  final String diseaseName;
  final String crop;
  final String disease;
  final double confidence;
  final List<Map<String, dynamic>> topPredictions;
  final Map<String, dynamic> recommendation;

  const DiseaseDetectionResult._({
    required this.scanId,
    required this.prediction,
    required this.modelId,
    required this.diseaseName,
    required this.crop,
    required this.disease,
    required this.confidence,
    required this.topPredictions,
    required this.recommendation,
  });

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];

    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Invalid $key.');
    }

    return value.trim();
  }

  factory DiseaseDetectionResult.fromJson(Map<String, dynamic> json) {
    final scanId = json['scan_id'];
    final confidence = json['confidence'];
    final top = json['top_predictions'];
    final recommendation = json['recommendation'];

    if (scanId is! int || scanId <= 0) {
      throw const FormatException('Invalid scan ID.');
    }

    if (confidence is! num ||
        !confidence.isFinite ||
        confidence < 0 ||
        confidence > 100) {
      throw const FormatException('Invalid confidence.');
    }

    if (top is! List || top.isEmpty) {
      throw const FormatException('Invalid top predictions.');
    }

    if (recommendation is! Map<String, dynamic> || recommendation.isEmpty) {
      throw const FormatException('Invalid recommendation.');
    }

    final predictions = <Map<String, dynamic>>[];

    for (final item in top) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid prediction entry.');
      }

      predictions.add(Map<String, dynamic>.unmodifiable(item));
    }

    return DiseaseDetectionResult._(
      scanId: scanId,
      prediction: _requiredString(json, 'prediction'),
      modelId: _requiredString(json, 'model_id'),
      diseaseName: _requiredString(json, 'disease_name'),
      crop: _requiredString(json, 'crop'),
      disease: _requiredString(json, 'disease'),
      confidence: confidence.toDouble(),
      topPredictions: List.unmodifiable(predictions),
      recommendation: Map.unmodifiable(recommendation),
    );
  }
}
