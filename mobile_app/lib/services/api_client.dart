import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/dashboard_statistics.dart';
import '../models/disease_detection_result.dart';
import '../models/selected_leaf_image.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class ApiClient {
  static const _configuredUrl = String.fromEnvironment(
    'AGROCARE_API_URL',
    defaultValue: 'http://127.0.0.1:5000',
  );

  final HttpClient _http = HttpClient()
    ..connectionTimeout = const Duration(seconds: 15);

  late final Uri _baseUri;

  String? _session;
  int _sessionEpoch = 0;

  void _clearSession() {
    _session = null;
    _sessionEpoch++;
  }

  ApiClient({String? baseUrl}) {
    final uri = Uri.parse(baseUrl ?? _configuredUrl);

    final localDebug =
        kDebugMode && uri.scheme == 'http' && uri.host == '127.0.0.1';

    if ((!localDebug && uri.scheme != 'https') ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path.isNotEmpty && uri.path != '/')) {
      throw const ApiException('Invalid API configuration.');
    }

    _baseUri = uri;
  }

  bool get isAuthenticated => _session != null;

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    SelectedLeafImage? image,
    Duration responseTimeout = const Duration(seconds: 30),
  }) async {
    HttpClientRequest? activeRequest;
    final requestEpoch = _sessionEpoch;
    final sessionAtStart = _session;

    try {
      final request = await _http
          .openUrl(method, _baseUri.resolve(path))
          .timeout(const Duration(seconds: 20));

      activeRequest = request;

      if (requestEpoch != _sessionEpoch) {
        request.abort();
        throw const ApiException('Session changed. Please try again.', 409);
      }

      request.followRedirects = false;

      request.headers.set(HttpHeaders.acceptHeader, 'application/json');

      if (sessionAtStart != null) {
        request.cookies.add(Cookie('session', sessionAtStart));
      }

      if (image != null) {
        final random = Random.secure();

        final boundary =
            'AgroCare${List.generate(24, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join()}';

        final prefix = utf8.encode(
          '--$boundary\r\n'
          'Content-Disposition: form-data; '
          'name="image"; filename="${image.filename}"\r\n'
          'Content-Type: ${image.contentType}\r\n'
          '\r\n',
        );

        final suffix = utf8.encode('\r\n--$boundary--\r\n');

        request.headers.contentType = ContentType(
          'multipart',
          'form-data',
          parameters: {'boundary': boundary},
        );

        request.contentLength =
            prefix.length + image.bytes.length + suffix.length;

        request.add(prefix);
        request.add(image.bytes);
        request.add(suffix);
      } else if (body != null) {
        request.headers.contentType = ContentType.json;
        request.add(utf8.encode(jsonEncode(body)));
      }

      final response = await request.close().timeout(responseTimeout);

      final status = response.statusCode;

      final raw = await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 30));

      if (requestEpoch != _sessionEpoch) {
        throw const ApiException('Session changed. Please try again.', 409);
      }

      if (status == 401) {
        _clearSession();
      }

      if (status >= 200 && status < 300) {
        for (final cookie in response.cookies) {
          if (cookie.name != 'session') continue;

          if (cookie.secure && _baseUri.scheme != 'https') {
            _clearSession();
            continue;
          }

          final expired =
              cookie.value.isEmpty ||
              (cookie.maxAge != null && cookie.maxAge! <= 0) ||
              (cookie.expires != null &&
                  cookie.expires!.isBefore(DateTime.now()));

          _session = expired ? null : cookie.value;
        }
      }

      if (status >= 500) {
        throw ApiException('Server temporarily unavailable.', status);
      }

      final decoded = jsonDecode(raw);

      if (decoded is! Map<String, dynamic>) {
        throw const ApiException('Invalid server response.');
      }

      if (status < 200 || status >= 300 || decoded['success'] != true) {
        final message = decoded['message'];

        throw ApiException(
          message is String && message.length <= 200
              ? message
              : 'Request failed.',
          status,
        );
      }

      return decoded;
    } on TimeoutException {
      activeRequest?.abort();

      if (image != null) {
        throw const ApiException(
          'Analysis timed out. Check scan history before trying again.',
        );
      }

      throw const ApiException('Connection timed out.');
    } on ApiException {
      rethrow;
    } on Exception {
      activeRequest?.abort();

      if (image != null) {
        throw const ApiException(
          'Unable to confirm scan result. '
          'Check scan history before trying again.',
        );
      }

      throw const ApiException('Unable to connect to AgroCare AI.');
    }
  }

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    await _request(
      'POST',
      '/api/register',
      body: {
        'full_name': fullName.trim(),
        'email': email.trim(),
        'password': password,
      },
    );
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    _clearSession();

    try {
      await _request(
        'POST',
        '/api/login',
        body: {'email': email.trim(), 'password': password},
      );

      if (_session == null) {
        throw const ApiException('Session was not established.');
      }

      return await getProfile();
    } catch (_) {
      _clearSession();
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getProfile() async {
    if (_session == null) {
      throw const ApiException('Please login first.', 401);
    }

    final data = await _request('GET', '/api/profile');
    final user = data['user'];

    if (user is! Map<String, dynamic> ||
        user['user_id'] is! int ||
        user['full_name'] is! String ||
        user['email'] is! String) {
      throw const ApiException('Invalid profile response.');
    }

    return user;
  }

  Future<DashboardStatistics> getStatistics() async {
    if (_session == null) {
      throw const ApiException('Please login first.', 401);
    }

    final data = await _request('GET', '/api/scans/statistics');

    final statistics = data['statistics'];

    if (statistics is! Map<String, dynamic>) {
      throw const ApiException('Invalid statistics response.');
    }

    try {
      return DashboardStatistics.fromJson(statistics);
    } on FormatException {
      throw const ApiException('Invalid dashboard data.');
    }
  }

  Future<DiseaseDetectionResult> detectImage(SelectedLeafImage image) async {
    if (_session == null) {
      throw const ApiException('Please login first.', 401);
    }

    late final SelectedLeafImage upload;

    try {
      upload = SelectedLeafImage.fromBytes(image.bytes.sublist(0));
    } on FormatException {
      throw const ApiException('Invalid selected image.');
    }

    final data = await _request(
      'POST',
      '/api/detect',
      image: upload,
      responseTimeout: const Duration(seconds: 120),
    );

    try {
      return DiseaseDetectionResult.fromJson(data);
    } on FormatException {
      throw const ApiException(
        'Invalid analysis response. '
        'Check scan history before trying again.',
      );
    }
  }

  Future<void> logout() async {
    _sessionEpoch++;
    try {
      if (_session != null) {
        await _request('POST', '/api/logout');
      }
    } finally {
      _clearSession();
    }
  }

  void dispose() {
    _clearSession();
    _http.close(force: true);
  }
}
