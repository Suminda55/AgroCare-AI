import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:agrocare_ai/models/scan_history.dart';
import 'package:agrocare_ai/models/scan_report.dart';
import 'package:agrocare_ai/services/api_client.dart';

Map<String, dynamic> reportJson({int id = 17}) => {
  'scan_id': id,
  'class_name': 'Tomato___Late_blight',
  'display_name': 'Tomato - Late blight',
  'prediction_status': 'disease',
  'confidence': 75.74,
  'scan_date': '2026-12-24T11:20:00',
  'image_url': '/api/scans/$id/image',
  'recommendation': {'class_name': 'Tomato___Late_blight'},
  'guidance_type': 'current_knowledge_base',
  'inference_repeated': false,
};

final mockJpeg = <int>[255, 216, 255, 224, 1, 2, 3, 255, 217];

void main() {
  group('Historical report model', () {
    test('Original saved prediction is recovered', () {
      final result = ScanReport.fromJson(reportJson(), expectedScanId: 17);

      expect(result.scan.scanId, 17);
      expect(result.scan.confidence, 75.74);
      expect(result.scan.status, ScanPredictionStatus.disease);
      expect(result.recommendation, isNotNull);

      expect(result.recommendation!['class_name'], 'Tomato___Late_blight');
    });

    test('Unexpected report ID is rejected', () {
      expect(
        () => ScanReport.fromJson(reportJson(id: 18), expectedScanId: 17),
        throwsFormatException,
      );
    });

    test('Untrusted image URLs are rejected', () {
      for (final url in [
        'https://example.test/image.jpg',
        '//example.test/image.jpg',
        '/api/scans/18/image',
        '/api/scans/17/../18/image',
        '/api/scans/17/image?external=true',
      ]) {
        final json = reportJson();
        json['image_url'] = url;

        expect(
          () => ScanReport.fromJson(json, expectedScanId: 17),
          throwsFormatException,
        );
      }
    });

    test('Invalid historical report semantics are rejected', () {
      final repeated = reportJson();
      repeated['inference_repeated'] = true;

      final guidance = reportJson();
      guidance['guidance_type'] = 'unknown';

      for (final json in [repeated, guidance]) {
        expect(
          () => ScanReport.fromJson(json, expectedScanId: 17),
          throwsFormatException,
        );
      }
    });

    test('Legacy report does not expose unsupported guidance', () {
      final json = reportJson();

      json['class_name'] = null;
      json['prediction_status'] = 'unclassified';
      json['display_name'] = 'Not analyzed yet';
      json['scan_date'] = null;

      final result = ScanReport.fromJson(json, expectedScanId: 17);

      expect(result.scan.status, ScanPredictionStatus.unclassified);

      expect(result.scan.confidence, isNull);
      expect(result.recommendation, isNull);
    });

    test('Invalid stored confidence is rejected', () {
      for (final value in [-1, 101, double.nan, '75.74']) {
        final json = reportJson();
        json['confidence'] = value;

        expect(
          () => ScanReport.fromJson(json, expectedScanId: 17),
          throwsFormatException,
        );
      }
    });
  });

  group('Protected historical report API', () {
    late HttpServer server;
    late ApiClient api;

    late int reportRequests;
    late int imageRequests;
    late int redirectRequests;

    late bool reportSessionReceived;
    late bool imageSessionReceived;

    late int reportStatus;
    late int imageStatus;

    late String imageMime;
    late List<int> imageBytes;

    Completer<void>? imageStarted;
    Completer<void>? imageRelease;

    setUp(() async {
      reportRequests = 0;
      imageRequests = 0;
      redirectRequests = 0;

      reportSessionReceived = false;
      imageSessionReceived = false;

      reportStatus = 200;
      imageStatus = 200;

      imageMime = 'image/jpeg';
      imageBytes = mockJpeg;

      imageStarted = null;
      imageRelease = null;

      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);

      server.listen((request) async {
        await request.drain<void>();

        final response = request.response;

        final sessionReceived = request.cookies.any(
          (cookie) =>
              cookie.name == 'session' && cookie.value == 'mock-report-session',
        );

        Future<void> sendJson(
          Map<String, dynamic> payload, {
          int status = 200,
        }) async {
          response.statusCode = status;
          response.headers.contentType = ContentType.json;
          response.write(jsonEncode(payload));
          await response.close();
        }

        try {
          switch (request.uri.path) {
            case '/api/login':
              response.cookies.add(
                Cookie('session', 'mock-report-session')..httpOnly = true,
              );

              await sendJson({'success': true});
              return;

            case '/api/profile':
              await sendJson({
                'success': true,
                'user': {
                  'user_id': 1,
                  'full_name': 'Test User',
                  'email': 'test@example.test',
                },
              });
              return;

            case '/api/logout':
              await sendJson({'success': true});
              return;

            case '/api/scans/17/report':
              reportRequests++;
              reportSessionReceived = sessionReceived;

              if (!sessionReceived || reportStatus != 200) {
                await sendJson({
                  'success': false,
                  'message': 'Report unavailable',
                }, status: !sessionReceived ? 401 : reportStatus);

                return;
              }

              await sendJson({'success': true, 'report': reportJson()});
              return;

            case '/api/scans/17/image':
              imageRequests++;
              imageSessionReceived = sessionReceived;

              if (!sessionReceived) {
                await sendJson({'success': false}, status: 401);
                return;
              }

              if (imageStatus == 302) {
                response.statusCode = 302;

                response.headers.set(
                  HttpHeaders.locationHeader,
                  '/redirect-target',
                );

                await response.close();
                return;
              }

              if (imageStatus != 200) {
                await sendJson({'success': false}, status: imageStatus);
                return;
              }

              final started = imageStarted;
              final release = imageRelease;

              if (started != null && release != null) {
                started.complete();
                await release.future;
              }

              response.headers.contentType = ContentType.parse(imageMime);

              response.contentLength = imageBytes.length;
              response.add(imageBytes);

              await response.close();
              return;

            case '/redirect-target':
              redirectRequests++;
              await sendJson({'success': true});
              return;

            default:
              await sendJson({'success': false}, status: 404);
          }
        } on HttpException {
          // Client may abort a rejected response.
        } on SocketException {
          // Client may close a challenged connection.
        }
      });

      api = ApiClient(baseUrl: 'http://127.0.0.1:${server.port}');
    });

    tearDown(() async {
      final release = imageRelease;

      if (release != null && !release.isCompleted) {
        release.complete();
      }

      api.dispose();
      await server.close(force: true);
    });

    Future<void> login() async {
      await api.login(
        email: 'test@example.test',
        password: 'synthetic-test-password',
      );
    }

    test('Unauthenticated report and image access is blocked', () async {
      await expectLater(api.getScanReport(17), throwsA(isA<ApiException>()));

      await expectLater(api.getScanImage(17), throwsA(isA<ApiException>()));

      expect(reportRequests, 0);
      expect(imageRequests, 0);
    });

    test('Invalid scan IDs are blocked before network access', () async {
      await login();

      for (final id in [0, -1]) {
        await expectLater(api.getScanReport(id), throwsA(isA<ApiException>()));

        await expectLater(api.getScanImage(id), throwsA(isA<ApiException>()));
      }

      expect(reportRequests, 0);
      expect(imageRequests, 0);
    });

    test('Authorized report and original image are retrieved', () async {
      await login();

      final report = await api.getScanReport(17);
      final image = await api.getScanImage(17);

      expect(report.scan.scanId, 17);
      expect(report.scan.confidence, 75.74);

      expect(image.bytes, orderedEquals(mockJpeg));
      expect(image.contentType, 'image/jpeg');

      expect(reportSessionReceived, isTrue);
      expect(imageSessionReceived, isTrue);

      expect(reportRequests, 1);
      expect(imageRequests, 1);
    });

    test('Missing or non-owned reports and images are rejected', () async {
      await login();

      reportStatus = 404;
      imageStatus = 404;

      await expectLater(api.getScanReport(17), throwsA(isA<ApiException>()));

      await expectLater(api.getScanImage(17), throwsA(isA<ApiException>()));

      expect(api.isAuthenticated, isTrue);
    });

    test('Expired image session clears authentication', () async {
      await login();

      imageStatus = 401;

      await expectLater(
        api.getScanImage(17),
        throwsA(
          isA<ApiException>().having(
            (error) => error.statusCode,
            'statusCode',
            401,
          ),
        ),
      );

      expect(api.isAuthenticated, isFalse);
    });

    test('Image redirects are never followed', () async {
      await login();

      imageStatus = 302;

      await expectLater(api.getScanImage(17), throwsA(isA<ApiException>()));

      expect(redirectRequests, 0);
    });

    test('Unsupported MIME and invalid signatures are rejected', () async {
      await login();

      imageMime = 'text/html';

      await expectLater(api.getScanImage(17), throwsA(isA<ApiException>()));

      imageMime = 'image/jpeg';
      imageBytes = [1, 2, 3, 4, 5];

      await expectLater(api.getScanImage(17), throwsA(isA<ApiException>()));
    });

    test('Oversized image response is rejected', () async {
      await login();

      imageBytes = Uint8List(10 * 1024 * 1024 + 1);

      await expectLater(api.getScanImage(17), throwsA(isA<ApiException>()));
    });

    test('Old image response is rejected after logout', () async {
      await login();

      imageStarted = Completer<void>();
      imageRelease = Completer<void>();

      final pendingImage = api.getScanImage(17);

      final assertion = expectLater(pendingImage, throwsA(isA<ApiException>()));

      try {
        await imageStarted!.future.timeout(const Duration(seconds: 10));

        await api.logout();

        expect(api.isAuthenticated, isFalse);
      } finally {
        if (!imageRelease!.isCompleted) {
          imageRelease!.complete();
        }
      }

      await assertion;
    });
  });
}
