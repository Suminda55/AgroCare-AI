class DailyScanActivity {
  final String date;
  final int count;

  const DailyScanActivity({required this.date, required this.count});

  factory DailyScanActivity.fromJson(Map<String, dynamic> json) {
    final date = json['date'];
    final count = json['count'];

    if (date is! String ||
        !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(date) ||
        count is! int ||
        count < 0) {
      throw const FormatException('Invalid daily activity');
    }

    final parsed = DateTime.tryParse(date);

    if (parsed == null || parsed.toIso8601String().substring(0, 10) != date) {
      throw const FormatException('Invalid activity date');
    }

    return DailyScanActivity(date: date, count: count);
  }
}

class DashboardStatistics {
  final int totalScans;
  final int healthyPredictions;
  final int diseasePredictions;
  final int unclassifiedScans;
  final double? averageConfidence;
  final int confidenceSampleCount;
  final List<DailyScanActivity> dailyActivity;

  const DashboardStatistics({
    required this.totalScans,
    required this.healthyPredictions,
    required this.diseasePredictions,
    required this.unclassifiedScans,
    required this.averageConfidence,
    required this.confidenceSampleCount,
    required this.dailyActivity,
  });

  factory DashboardStatistics.fromJson(Map<String, dynamic> json) {
    int readCount(String key) {
      final value = json[key];

      if (value is! int || value < 0) {
        throw FormatException('Invalid count: $key');
      }

      return value;
    }

    final confidenceCount = readCount('confidence_sample_count');

    final rawConfidence = json['average_confidence'];

    double? average;

    if (rawConfidence != null) {
      if (rawConfidence is! num ||
          !rawConfidence.isFinite ||
          rawConfidence < 0 ||
          rawConfidence > 100) {
        throw const FormatException('Invalid confidence');
      }

      average = rawConfidence.toDouble();
    }

    if (confidenceCount == 0) {
      average = null;
    } else if (average == null) {
      throw const FormatException('Missing average confidence');
    }

    final rawActivity = json['daily_activity'];

    if (rawActivity is! List || rawActivity.length != 7) {
      throw const FormatException('Invalid weekly activity');
    }

    final activity = rawActivity.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('Invalid activity record');
      }

      return DailyScanActivity.fromJson(item);
    }).toList();

    return DashboardStatistics(
      totalScans: readCount('total_scans'),
      healthyPredictions: readCount('healthy_predictions'),
      diseasePredictions: readCount('disease_predictions'),
      unclassifiedScans: readCount('unclassified_scans'),
      averageConfidence: average,
      confidenceSampleCount: confidenceCount,
      dailyActivity: List.unmodifiable(activity),
    );
  }
}
