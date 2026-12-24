import 'scan_history.dart';

class ScanReport {
  final ScanHistoryEntry scan;
  final Map<String, dynamic>? recommendation;

  const ScanReport._({required this.scan, required this.recommendation});

  factory ScanReport.fromJson(
    Map<String, dynamic> json, {
    required int expectedScanId,
  }) {
    final scan = ScanHistoryEntry.fromJson({
      'scan_id': json['scan_id'],
      'disease_name': json['class_name'],
      'display_name': json['display_name'],
      'prediction_status': json['prediction_status'],
      'confidence': json['confidence'],
      'scan_date': json['scan_date'],
    });

    if (scan.scanId != expectedScanId) {
      throw const FormatException('Report scan ID mismatch.');
    }

    if (json['image_url'] != '/api/scans/$expectedScanId/image') {
      throw const FormatException('Invalid report image path.');
    }

    if (json['inference_repeated'] != false ||
        json['guidance_type'] != 'current_knowledge_base') {
      throw const FormatException('Unexpected report metadata.');
    }

    Map<String, dynamic>? recommendation;

    final raw = json['recommendation'];

    if (scan.status != ScanPredictionStatus.unclassified &&
        raw is Map<String, dynamic>) {
      recommendation = Map<String, dynamic>.unmodifiable(raw);
    }

    return ScanReport._(scan: scan, recommendation: recommendation);
  }
}
