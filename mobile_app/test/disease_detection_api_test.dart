import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:agrocare_ai/models/selected_leaf_image.dart';
import 'package:agrocare_ai/services/api_client.dart';

void main() {
  late HttpServer server;
  late ApiClient api;

  late int uploads;
  late bool rejectSession;
  late double confidence;

  String? boundary;
  String? mimeType;
  String? uploadMethod;
  List<int>? uploadBody;
  bool? sessionReceived;

  Completer<void>? uploadArrived;
  Completer<void>? releaseResponse;

  final imageBytes = Uint8List.fromList([
    255,
    216,
    255,
    224,
    1,
    2,
    3,
    255,
    217,
  ]);

  SelectedLeafImage selectedImage() => SelectedLeafImage.fromBytes(imageBytes);

  Map<String, dynamic> resultJson() => {
    'success': true,
    'scan_id': 101,
    'prediction': 'Potato - Early blight',
    'model_id': 'test-model',
    'disease_name': 'Potato___Early_blight',
    'crop': 'Potato',
    'disease': 'Early blight',
    'confidence': confidence,
    'top_predictions': [
      {'crop': 'Potato', 'disease': 'Early blight', 'confidence': confidence},
    ],
    'recommendation': {'display_name': 'Potato - Early blight'},
  };

  setUp(() async {
    uploads = 0;
    rejectSession = false;
    confidence = 98.33;

    boundary = null;
    mimeType = null;
    uploadMethod = null;
    uploadBody = null;
    sessionReceived = null;

    uploadArrived = null;
    releaseResponse = null;

    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);

    server.listen((request) async {
      final bytes = await request.fold<List<int>>(
        <int>[],
        (buffer, chunk) => buffer..addAll(chunk),
      );

      final response = request.response;

      response.headers.contentType = ContentType.json;

      Map<String, dynamic> payload;

      switch (request.uri.path) {
        case '/api/login':
          response.cookies.add(
            Cookie('session', 'mock-session')..httpOnly = true,
          );

          payload = {'success': true};
          break;

        case '/api/profile':
          payload = {
            'success': true,
            'user': {
              'user_id': 1,
              'full_name': 'Test User',
              'email': 'test@example.test',
            },
          };
          break;

        case '/api/logout':
          payload = {'success': true};
          break;

        case '/api/detect':
          uploads++;

          uploadMethod = request.method;
          uploadBody = bytes;

          final type = request.headers.contentType;
          mimeType = type?.mimeType;
          boundary = type?.parameters['boundary'];

          sessionReceived = request.cookies.any(
            (cookie) =>
                cookie.name == 'session' && cookie.value == 'mock-session',
          );

          final arrived = uploadArrived;
          final release = releaseResponse;

          arrived?.complete();

          if (release != null) {
            await release.future;
          }

          if (rejectSession) {
            response.statusCode = 401;

            payload = {'success': false, 'message': 'Please login first'};
          } else {
            response.statusCode = 201;
            payload = resultJson();
          }

          break;

        default:
          response.statusCode = 404;
          payload = {'success': false};
      }

      response.write(jsonEncode(payload));
      await response.close();
    });

    api = ApiClient(baseUrl: 'http://127.0.0.1:${server.port}');
  });

  tearDown(() async {
    final release = releaseResponse;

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

  test('Unauthenticated image upload is blocked', () async {
    await expectLater(
      api.detectImage(selectedImage()),
      throwsA(
        isA<ApiException>().having(
          (error) => error.statusCode,
          'statusCode',
          401,
        ),
      ),
    );

    expect(uploads, 0);
  });

  test('Authenticated multipart upload preserves image bytes', () async {
    await login();

    final result = await api.detectImage(selectedImage());

    expect(uploads, 1);
    expect(uploadMethod, 'POST');
    expect(mimeType, 'multipart/form-data');
    expect(sessionReceived, isTrue);
    expect(boundary, isNotNull);

    final prefix = utf8.encode(
      '--$boundary\r\n'
      'Content-Disposition: form-data; '
      'name="image"; filename="leaf.jpg"\r\n'
      'Content-Type: image/jpeg\r\n\r\n',
    );

    final suffix = utf8.encode('\r\n--$boundary--\r\n');

    expect(uploadBody, orderedEquals([...prefix, ...imageBytes, ...suffix]));

    expect(result.scanId, 101);
    expect(result.confidence, 98.33);
    expect(result.crop, 'Potato');
    expect(result.topPredictions, hasLength(1));
    expect(result.recommendation, isNotEmpty);
  });

  test('Invalid confidence is rejected without automatic retry', () async {
    await login();

    confidence = 101;

    await expectLater(
      api.detectImage(selectedImage()),
      throwsA(
        isA<ApiException>().having(
          (error) => error.message,
          'message',
          contains('Invalid analysis response'),
        ),
      ),
    );

    expect(uploads, 1);
  });

  test('Expired session clears local authentication', () async {
    await login();

    rejectSession = true;

    await expectLater(
      api.detectImage(selectedImage()),
      throwsA(
        isA<ApiException>().having(
          (error) => error.statusCode,
          'statusCode',
          401,
        ),
      ),
    );

    expect(api.isAuthenticated, isFalse);
    expect(uploads, 1);
  });

  test('Old upload response is rejected after logout', () async {
    await login();

    uploadArrived = Completer<void>();
    releaseResponse = Completer<void>();

    final rejection = expectLater(
      api.detectImage(selectedImage()),
      throwsA(
        isA<ApiException>().having(
          (error) => error.statusCode,
          'statusCode',
          409,
        ),
      ),
    );

    try {
      await uploadArrived!.future.timeout(const Duration(seconds: 10));

      await api.logout();
    } finally {
      if (!releaseResponse!.isCompleted) {
        releaseResponse!.complete();
      }
    }

    await rejection;

    expect(api.isAuthenticated, isFalse);
  });
}
