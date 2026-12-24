enum ScanPredictionFilter { all, healthy, disease, unclassified }

enum ScanPredictionStatus { healthy, disease, unclassified }

class ScanHistoryEntry {
  final int scanId;
  final String? diseaseName;
  final String displayName;
  final ScanPredictionStatus status;
  final double? confidence;
  final DateTime? scanDate;

  const ScanHistoryEntry._({
    required this.scanId,
    required this.diseaseName,
    required this.displayName,
    required this.status,
    required this.confidence,
    required this.scanDate,
  });

  factory ScanHistoryEntry.fromJson(Map<String, dynamic> json) {
    final scanId = json['scan_id'];
    final diseaseName = json['disease_name'];
    final displayName = json['display_name'];
    final confidence = json['confidence'];
    final rawDate = json['scan_date'];

    if (scanId is! int || scanId <= 0) {
      throw const FormatException('Invalid scan ID.');
    }

    if (diseaseName != null && diseaseName is! String) {
      throw const FormatException('Invalid disease name.');
    }

    final status = switch (json['prediction_status']) {
      'healthy' => ScanPredictionStatus.healthy,
      'disease' => ScanPredictionStatus.disease,
      'unclassified' => ScanPredictionStatus.unclassified,
      _ => throw const FormatException('Invalid prediction status.'),
    };

    if (displayName is! String || displayName.trim().isEmpty) {
      throw const FormatException('Invalid scan display name.');
    }

    double? validatedConfidence;

    if (status != ScanPredictionStatus.unclassified && confidence != null) {
      if (confidence is! num ||
          !confidence.isFinite ||
          confidence < 0 ||
          confidence > 100) {
        throw const FormatException('Invalid scan confidence.');
      }

      validatedConfidence = confidence.toDouble();
    }

    DateTime? scanDate;

    if (rawDate != null) {
      if (rawDate is! String) {
        throw const FormatException('Invalid scan date.');
      }

      scanDate = DateTime.tryParse(rawDate);

      if (scanDate == null) {
        throw const FormatException('Invalid scan date.');
      }
    }

    return ScanHistoryEntry._(
      scanId: scanId,
      diseaseName: diseaseName as String?,
      displayName: displayName.trim(),
      status: status,
      confidence: validatedConfidence,
      scanDate: scanDate,
    );
  }
}

class ScanHistoryPage {
  final List<ScanHistoryEntry> scans;
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;

  const ScanHistoryPage._({
    required this.scans,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
  });

  bool get hasPrevious => page > 1;

  bool get hasNext => page < totalPages && page < 10000;

  factory ScanHistoryPage.fromJson(Map<String, dynamic> json) {
    final pagination = json['pagination'];
    final rawScans = json['scans'];

    if (pagination is! Map<String, dynamic> || rawScans is! List) {
      throw const FormatException('Invalid scan history response.');
    }

    final page = pagination['page'];
    final pageSize = pagination['page_size'];
    final totalCount = pagination['total_count'];
    final totalPages = pagination['total_pages'];

    if (page is! int ||
        page < 1 ||
        page > 10000 ||
        pageSize is! int ||
        pageSize < 1 ||
        pageSize > 50 ||
        totalCount is! int ||
        totalCount < 0 ||
        totalPages is! int ||
        totalPages < 0) {
      throw const FormatException('Invalid pagination metadata.');
    }

    final expectedPages = (totalCount + pageSize - 1) ~/ pageSize;

    if (totalPages != expectedPages && !(totalCount == 0 && totalPages == 1)) {
      throw const FormatException('Inconsistent pagination metadata.');
    }

    if (rawScans.length > pageSize || rawScans.length > totalCount) {
      throw const FormatException('Invalid scan count.');
    }

    final scans = <ScanHistoryEntry>[];
    final seenIds = <int>{};

    for (final item in rawScans) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid scan record.');
      }

      final scan = ScanHistoryEntry.fromJson(item);

      if (!seenIds.add(scan.scanId)) {
        throw const FormatException('Duplicate scan record.');
      }

      scans.add(scan);
    }

    return ScanHistoryPage._(
      scans: List<ScanHistoryEntry>.unmodifiable(scans),
      page: page,
      pageSize: pageSize,
      totalCount: totalCount,
      totalPages: totalPages,
    );
  }
}
