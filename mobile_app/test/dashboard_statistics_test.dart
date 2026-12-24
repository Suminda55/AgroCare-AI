import 'package:flutter_test/flutter_test.dart';
import 'package:agrocare_ai/models/dashboard_statistics.dart';

Map<String, dynamic> fixture({bool empty = false}) {
  return {
    'total_scans': empty ? 0 : 4,
    'healthy_predictions': empty ? 0 : 1,
    'disease_predictions': empty ? 0 : 3,
    'unclassified_scans': 0,
    'average_confidence': empty ? null : 84.32,
    'confidence_sample_count': empty ? 0 : 4,
    'daily_activity': List.generate(
      7,
      (index) => {
        'date': '2026-12-${17 + index}',
        'count': !empty && index == 6 ? 4 : 0,
      },
    ),
  };
}

void main() {
  test('Dashboard statistics mapping', () {
    final data = DashboardStatistics.fromJson(fixture());

    expect(data.totalScans, 4);
    expect(data.healthyPredictions, 1);
    expect(data.diseasePredictions, 3);
    expect(data.averageConfidence, 84.32);
    expect(data.dailyActivity.length, 7);
    expect(data.dailyActivity.last.count, 4);
  });

  test('Empty dashboard is handled safely', () {
    final data = DashboardStatistics.fromJson(fixture(empty: true));

    expect(data.totalScans, 0);
    expect(data.averageConfidence, isNull);
    expect(data.dailyActivity.every((day) => day.count == 0), isTrue);
  });

  test('Invalid confidence is rejected', () {
    final data = fixture();
    data['average_confidence'] = 150;

    expect(() => DashboardStatistics.fromJson(data), throwsFormatException);
  });

  test('Negative scan count is rejected', () {
    final data = fixture();
    data['total_scans'] = -1;

    expect(() => DashboardStatistics.fromJson(data), throwsFormatException);
  });

  test('Incomplete weekly activity is rejected', () {
    final data = fixture();
    data['daily_activity'] = [];

    expect(() => DashboardStatistics.fromJson(data), throwsFormatException);
  });

  test('Invalid calendar date is rejected', () {
    expect(
      () => DailyScanActivity.fromJson({'date': '2026-02-31', 'count': 2}),
      throwsFormatException,
    );
  });
}
