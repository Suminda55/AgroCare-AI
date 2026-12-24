import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:agrocare_ai/models/dashboard_statistics.dart';
import 'package:agrocare_ai/models/scan_history.dart';
import 'package:agrocare_ai/models/scan_report.dart';
import 'package:agrocare_ai/models/selected_leaf_image.dart';
import 'package:agrocare_ai/screens/dashboard_screen.dart';
import 'package:agrocare_ai/screens/scan_history_screen.dart';
import 'package:agrocare_ai/screens/scan_report_screen.dart';
import 'package:agrocare_ai/services/api_client.dart';

DashboardStatistics emptyStatistics() {
  return DashboardStatistics.fromJson({
    'total_scans': 0,
    'healthy_predictions': 0,
    'disease_predictions': 0,
    'unclassified_scans': 0,
    'average_confidence': null,
    'confidence_sample_count': 0,
    'daily_activity': [
      for (int day = 18; day <= 24; day++) {'date': '2026-12-$day', 'count': 0},
    ],
  });
}

ScanHistoryPage emptyHistory() {
  return ScanHistoryPage.fromJson({
    'success': true,
    'pagination': {
      'page': 1,
      'page_size': 10,
      'total_count': 0,
      'total_pages': 0,
    },
    'scans': <Map<String, dynamic>>[],
  });
}

ScanReport savedReport() {
  return ScanReport.fromJson({
    'scan_id': 17,
    'class_name': 'Tomato___Late_blight',
    'display_name': 'Tomato - Late blight',
    'prediction_status': 'disease',
    'confidence': 75.74,
    'scan_date': '2026-12-24T10:00:00',
    'image_url': '/api/scans/17/image',
    'recommendation': null,
    'guidance_type': 'current_knowledge_base',
    'inference_repeated': false,
  }, expectedScanId: 17);
}

class ScreenStateApi extends ApiClient {
  bool authenticated = true;

  int statisticsRequests = 0;
  int historyRequests = 0;
  int reportRequests = 0;
  int imageRequests = 0;

  String lastQuery = '';

  Future<DashboardStatistics> Function()? statisticsHandler;

  Future<ScanHistoryPage> Function()? historyHandler;

  Future<ScanReport> Function()? reportHandler;

  Future<SelectedLeafImage> Function()? imageHandler;

  @override
  bool get isAuthenticated => authenticated;

  @override
  Future<DashboardStatistics> getStatistics() async {
    statisticsRequests++;

    final handler = statisticsHandler;

    if (handler != null) {
      return handler();
    }

    return emptyStatistics();
  }

  @override
  Future<ScanHistoryPage> searchScans({
    String query = '',
    ScanPredictionFilter filter = ScanPredictionFilter.all,
    int page = 1,
    int pageSize = 20,
  }) async {
    historyRequests++;
    lastQuery = query;

    final handler = historyHandler;

    if (handler != null) {
      return handler();
    }

    return emptyHistory();
  }

  @override
  Future<ScanReport> getScanReport(int scanId) async {
    reportRequests++;

    final handler = reportHandler;

    if (handler != null) {
      return handler();
    }

    return savedReport();
  }

  @override
  Future<SelectedLeafImage> getScanImage(int scanId) async {
    imageRequests++;

    final handler = imageHandler;

    if (handler != null) {
      return handler();
    }

    throw const ApiException('Saved image unavailable.', 404);
  }
}

void main() {
  void configureView(WidgetTester tester) {
    tester.view.physicalSize = const Size(480, 1600);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Widget dashboard(ScreenStateApi api, {VoidCallback? expired}) {
    return MaterialApp(
      home: Scaffold(
        body: DashboardScreen(
          api: api,
          fullName: 'Test Farmer',
          onSessionExpired: expired ?? () {},
        ),
      ),
    );
  }

  Widget history(ScreenStateApi api, {VoidCallback? expired}) {
    return MaterialApp(
      home: Scaffold(
        body: ScanHistoryScreen(
          api: api,
          active: true,
          revision: 0,
          onSessionExpired: expired ?? () {},
        ),
      ),
    );
  }

  Widget report(ScreenStateApi api, {VoidCallback? expired}) {
    return MaterialApp(
      home: Scaffold(
        body: ScanReportScreen(
          api: api,
          scanId: 17,
          onBack: () {},
          onSessionExpired: expired ?? () {},
        ),
      ),
    );
  }

  testWidgets('Dashboard loading transitions to empty statistics', (
    tester,
  ) async {
    configureView(tester);

    final api = ScreenStateApi();
    addTearDown(api.dispose);

    final pending = Completer<DashboardStatistics>();

    api.statisticsHandler = () => pending.future;

    await tester.pumpWidget(dashboard(api));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    pending.complete(emptyStatistics());

    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);

    expect(find.text('No saved scans yet.'), findsOneWidget);

    expect(find.text('--'), findsOneWidget);
  });

  testWidgets('Dashboard connection error supports retry', (tester) async {
    configureView(tester);

    final api = ScreenStateApi();
    addTearDown(api.dispose);

    api.statisticsHandler = () async {
      throw const ApiException('Connection unavailable.');
    };

    await tester.pumpWidget(dashboard(api));
    await tester.pumpAndSettle();

    expect(find.text('Connection unavailable.'), findsOneWidget);

    api.statisticsHandler = null;

    await tester.tap(find.text('Try again'));

    await tester.pumpAndSettle();

    expect(api.statisticsRequests, 2);

    expect(find.text('No saved scans yet.'), findsOneWidget);
  });

  testWidgets('Dashboard expired session triggers callback', (tester) async {
    configureView(tester);

    final api = ScreenStateApi();
    addTearDown(api.dispose);

    int expired = 0;

    api.statisticsHandler = () async {
      api.authenticated = false;

      throw const ApiException('Session expired.', 401);
    };

    await tester.pumpWidget(dashboard(api, expired: () => expired++));

    await tester.pumpAndSettle();

    expect(expired, 1);
    expect(find.text('Total scans'), findsNothing);
  });

  testWidgets('History loading transitions to empty results', (tester) async {
    configureView(tester);

    final api = ScreenStateApi();
    addTearDown(api.dispose);

    final pending = Completer<ScanHistoryPage>();

    api.historyHandler = () => pending.future;

    await tester.pumpWidget(history(api));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    pending.complete(emptyHistory());

    await tester.pumpAndSettle();

    expect(find.text('No matching scans found.'), findsOneWidget);

    expect(find.text('0 matching scans'), findsOneWidget);
  });

  testWidgets('History search supports no matching records', (tester) async {
    configureView(tester);

    final api = ScreenStateApi();
    addTearDown(api.dispose);

    await tester.pumpWidget(history(api));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'No matching crop');

    await tester.tap(find.text('Search'));

    await tester.pumpAndSettle();

    expect(api.lastQuery, 'No matching crop');
    expect(api.historyRequests, 2);

    expect(find.text('No matching scans found.'), findsOneWidget);
  });

  testWidgets('History error supports retry', (tester) async {
    configureView(tester);

    final api = ScreenStateApi();
    addTearDown(api.dispose);

    api.historyHandler = () async {
      throw const ApiException('Unable to load history.');
    };

    await tester.pumpWidget(history(api));
    await tester.pumpAndSettle();

    expect(find.text('Unable to load history.'), findsOneWidget);

    api.historyHandler = null;

    await tester.tap(find.text('Try again'));

    await tester.pumpAndSettle();

    expect(api.historyRequests, 2);

    expect(find.text('No matching scans found.'), findsOneWidget);
  });

  testWidgets('History session expiration triggers callback', (tester) async {
    configureView(tester);

    final api = ScreenStateApi();
    addTearDown(api.dispose);

    int expired = 0;

    api.historyHandler = () async {
      api.authenticated = false;

      throw const ApiException('Session expired.', 401);
    };

    await tester.pumpWidget(history(api, expired: () => expired++));

    await tester.pumpAndSettle();

    expect(expired, 1);

    expect(find.text('View Report'), findsNothing);
  });

  testWidgets('Missing report image preserves saved prediction', (
    tester,
  ) async {
    configureView(tester);

    final api = ScreenStateApi();
    addTearDown(api.dispose);

    await tester.pumpWidget(report(api));

    await tester.pumpAndSettle();

    expect(api.imageRequests, 1);

    expect(
      find.text('The original scan image is unavailable.'),
      findsOneWidget,
    );

    expect(find.text('Tomato - Late blight'), findsOneWidget);

    expect(find.text('75.74%'), findsOneWidget);
  });

  testWidgets('Failed report does not fetch image and supports retry', (
    tester,
  ) async {
    configureView(tester);

    final api = ScreenStateApi();
    addTearDown(api.dispose);

    api.reportHandler = () async {
      throw const ApiException('Report unavailable.', 404);
    };

    await tester.pumpWidget(report(api));

    await tester.pumpAndSettle();

    expect(api.imageRequests, 0);

    expect(find.text('Unable to load the saved scan report.'), findsOneWidget);

    api.reportHandler = null;

    await tester.tap(find.text('Try again'));

    await tester.pumpAndSettle();

    expect(api.reportRequests, 2);
    expect(api.imageRequests, 1);

    expect(find.text('Tomato - Late blight'), findsOneWidget);
  });

  testWidgets('Historical report session expiration is handled', (
    tester,
  ) async {
    configureView(tester);

    final api = ScreenStateApi();
    addTearDown(api.dispose);

    int expired = 0;

    api.reportHandler = () async {
      api.authenticated = false;

      throw const ApiException('Session expired.', 401);
    };

    await tester.pumpWidget(report(api, expired: () => expired++));

    await tester.pump();

    expect(expired, 1);
    expect(api.imageRequests, 0);

    expect(find.text('Tomato - Late blight'), findsNothing);
  });
}
