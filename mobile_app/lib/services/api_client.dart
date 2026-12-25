import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data' show BytesBuilder;
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/account_profile.dart';
import '../models/dashboard_statistics.dart';
import '../models/scan_history.dart';
import '../models/scan_report.dart';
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
  static const _configuredUrl = String.fromEnvironment('AGROCARE_API_URL');

  static const _debugUrl = 'http://127.0.0.1:5000';

  static String get _defaultUrl =>
      _configuredUrl.isEmpty && kDebugMode ? _debugUrl : _configuredUrl;

  late final HttpClient _http;

  late final Uri _baseUri;

  String? _session;
  int _sessionEpoch = 0;

  int? _accountUserId;
  int? _accountOperationEpoch;

  void _clearSession() {
    _session = null;
    _accountUserId = null;
    _accountOperationEpoch = null;
    _sessionEpoch++;
  }

  static Uri validateApiUrl(String value, {required bool debugMode}) {
    if (value.isEmpty || value.contains(RegExp(r'[\s\\]'))) {
      throw const ApiException('Invalid API configuration.');
    }

    final uri = Uri.tryParse(value);

    if (uri == null) {
      throw const ApiException('Invalid API configuration.');
    }

    final localDebug =
        debugMode && uri.scheme == 'http' && uri.host == '127.0.0.1';

    if ((!localDebug && uri.scheme != 'https') ||
        !uri.hasAuthority ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.authority.contains('@') ||
        uri.hasQuery ||
        uri.hasFragment ||
        (uri.path.isNotEmpty && uri.path != '/') ||
        uri.port < 1 ||
        uri.port > 65535) {
      throw const ApiException('Invalid API configuration.');
    }

    return uri;
  }

  ApiClient({String? baseUrl}) {
    _baseUri = validateApiUrl(baseUrl ?? _defaultUrl, debugMode: kDebugMode);

    _http = HttpClient()..connectionTimeout = const Duration(seconds: 15);
  }

  bool get isAuthenticated => _session != null;

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    SelectedLeafImage? image,
    String? csrfToken,
    bool clearSessionOnNotFound = false,
    bool passwordChange = false,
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

      if (csrfToken != null) {
        request.headers.set('X-CSRF-Token', csrfToken);
      }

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

      final successfulStatus = status >= 200 && status < 300;

      if (status == 401 ||
          (clearSessionOnNotFound && status == 404) ||
          (passwordChange && (successfulStatus || status == 409))) {
        _clearSession();
      } else if (successfulStatus) {
        for (final cookie in response.cookies) {
          if (cookie.name != 'session') continue;

          if (cookie.secure && _baseUri.scheme != 'https') {
            _clearSession();
            break;
          }

          final expired =
              cookie.value.isEmpty ||
              (cookie.maxAge != null && cookie.maxAge! <= 0) ||
              (cookie.expires != null &&
                  cookie.expires!.isBefore(DateTime.now()));

          if (expired) {
            _clearSession();
            break;
          }

          if (_session == sessionAtStart) {
            _session = cookie.value;
          }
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
    final loginEpoch = _sessionEpoch;

    try {
      await _request(
        'POST',
        '/api/login',
        body: {'email': email.trim(), 'password': password},
      );

      if (loginEpoch != _sessionEpoch || _session == null) {
        throw const ApiException('Session was not established.');
      }

      return await getProfile();
    } catch (_) {
      if (loginEpoch == _sessionEpoch) {
        _clearSession();
      }
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getProfile() async {
    if (_session == null) {
      throw const ApiException('Please login first.', 401);
    }

    final epoch = _sessionEpoch;

    final data = await _request(
      'GET',
      '/api/profile',
      clearSessionOnNotFound: true,
    );

    if (epoch != _sessionEpoch || _session == null) {
      throw const ApiException('Session changed. Please sign in again.', 409);
    }

    final user = data['user'];

    if (user is! Map<String, dynamic> ||
        user['user_id'] is! int ||
        user['full_name'] is! String ||
        user['email'] is! String) {
      throw const ApiException('Invalid profile response.');
    }

    final id = user['user_id'] as int;

    if (id <= 0 || (_accountUserId != null && _accountUserId != id)) {
      _clearSession();

      throw const ApiException('Account identity validation failed.');
    }

    _accountUserId = id;

    return user;
  }

  int _beginAccountOperation() {
    if (_session == null || _accountUserId == null) {
      throw const ApiException('Please sign in first.', 401);
    }

    final epoch = _sessionEpoch;

    if (_accountOperationEpoch == epoch) {
      throw const ApiException('Another account request is in progress.', 409);
    }

    _accountOperationEpoch = epoch;

    return epoch;
  }

  void _endAccountOperation(int epoch) {
    if (_accountOperationEpoch == epoch) {
      _accountOperationEpoch = null;
    }
  }

  void _checkAccountSession(int epoch) {
    if (epoch != _sessionEpoch || _session == null || _accountUserId == null) {
      throw const ApiException('Session changed. Please sign in again.', 409);
    }
  }

  AccountProfile _parseAccountProfile(dynamic raw, int epoch) {
    _checkAccountSession(epoch);

    if (raw is! Map<String, dynamic>) {
      throw const ApiException('Invalid account profile response.');
    }

    if (raw['user_id'] != _accountUserId) {
      _clearSession();

      throw const ApiException('Account identity validation failed.');
    }

    try {
      return AccountProfile.fromJson(raw, expectedUserId: _accountUserId);
    } on FormatException {
      throw const ApiException('Invalid account profile data.');
    }
  }

  Future<({AccountProfile profile, String csrfToken})> _readAccountProfile(
    int epoch,
  ) async {
    _checkAccountSession(epoch);

    final data = await _request(
      'GET',
      '/api/profile',
      clearSessionOnNotFound: true,
    );

    final profile = _parseAccountProfile(data['user'], epoch);

    final token = data['csrf_token'];

    if (token is! String ||
        token.length != 43 ||
        !RegExp(r'^[A-Za-z0-9_-]{43}$').hasMatch(token)) {
      throw const ApiException('Invalid profile security token.');
    }

    return (profile: profile, csrfToken: token);
  }

  Future<AccountProfile> getAccountProfile() async {
    final epoch = _beginAccountOperation();

    try {
      final result = await _readAccountProfile(epoch);

      _checkAccountSession(epoch);

      return result.profile;
    } finally {
      _endAccountOperation(epoch);
    }
  }

  Future<AccountProfile> updateFullName(String fullName) async {
    final epoch = _beginAccountOperation();

    try {
      final name = fullName.trim();

      if (name.isEmpty ||
          name.runes.length > 100 ||
          name.runes.any(
            (value) => value < 32 || (value >= 127 && value <= 159),
          )) {
        throw const ApiException(
          'Enter a valid full name of up to 100 characters.',
          400,
        );
      }

      final context = await _readAccountProfile(epoch);

      _checkAccountSession(epoch);

      final data = await _request(
        'PATCH',
        '/api/profile',
        csrfToken: context.csrfToken,
        clearSessionOnNotFound: true,
        body: {'full_name': name},
      );

      _checkAccountSession(epoch);

      final raw = data['user'];

      if (raw is! Map<String, dynamic>) {
        throw const ApiException(
          'Invalid profile update response. Reload the profile.',
        );
      }

      final updated = _parseAccountProfile({
        ...raw,
        'created_at': context.profile.createdAt?.toIso8601String(),
      }, epoch);

      if (updated.email != context.profile.email) {
        _clearSession();

        throw const ApiException('Account identity validation failed.');
      }

      return updated;
    } finally {
      _endAccountOperation(epoch);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final epoch = _beginAccountOperation();

    bool submitted = false;

    try {
      if (currentPassword.isEmpty || currentPassword.runes.length > 128) {
        throw const ApiException('Enter your current password.', 400);
      }

      final length = newPassword.runes.length;

      if (length < 15 || length > 128) {
        throw const ApiException(
          'New password must contain 15 to 128 characters.',
          400,
        );
      }

      if (currentPassword == newPassword) {
        throw const ApiException('Choose a different new password.', 400);
      }

      final context = await _readAccountProfile(epoch);

      _checkAccountSession(epoch);

      submitted = true;

      final data = await _request(
        'POST',
        '/api/profile/password',
        csrfToken: context.csrfToken,
        clearSessionOnNotFound: true,
        passwordChange: true,
        body: {
          'current_password': currentPassword,
          'new_password': newPassword,
        },
      );

      if (data['reauthentication_required'] != true) {
        throw const ApiException(
          'Password change response could not be confirmed. '
          'Please sign in again.',
        );
      }
    } on ApiException catch (error) {
      if (submitted &&
          epoch == _sessionEpoch &&
          error.statusCode != 400 &&
          error.statusCode != 403) {
        _clearSession();
      }

      rethrow;
    } finally {
      _endAccountOperation(epoch);
    }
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

  Future<ScanHistoryPage> searchScans({
    String query = '',
    ScanPredictionFilter filter = ScanPredictionFilter.all,
    int page = 1,
    int pageSize = 20,
  }) async {
    if (_session == null) {
      throw const ApiException('Please login first.', 401);
    }

    final normalized = query.trim();

    final words = normalized
        .replaceAll('_', ' ')
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .length;

    if (normalized.runes.length > 80 || words > 8) {
      throw const ApiException('Search query is too long.', 400);
    }

    if (page < 1 || page > 10000 || pageSize < 1 || pageSize > 50) {
      throw const ApiException('Invalid pagination request.', 400);
    }

    final path = Uri(
      path: '/api/scans/search',
      queryParameters: {
        'q': normalized,
        'status': filter.name,
        'page': page.toString(),
        'page_size': pageSize.toString(),
      },
    ).toString();

    final data = await _request('GET', path);

    try {
      final result = ScanHistoryPage.fromJson(data);

      if (result.page != page || result.pageSize != pageSize) {
        throw const FormatException('Unexpected pagination response.');
      }

      return result;
    } on FormatException {
      throw const ApiException('Invalid scan history data.');
    }
  }

  Future<ScanReport> getScanReport(int scanId) async {
    if (_session == null) {
      throw const ApiException('Please login first.', 401);
    }

    if (scanId <= 0) {
      throw const ApiException('Invalid scan ID.', 400);
    }

    final data = await _request('GET', '/api/scans/$scanId/report');

    final report = data['report'];

    if (report is! Map<String, dynamic>) {
      throw const ApiException('Invalid scan report response.');
    }

    try {
      return ScanReport.fromJson(report, expectedScanId: scanId);
    } on FormatException {
      throw const ApiException('Invalid saved scan report.');
    }
  }

  Future<SelectedLeafImage> getScanImage(int scanId) async {
    final sessionAtStart = _session;

    if (sessionAtStart == null) {
      throw const ApiException('Please login first.', 401);
    }

    if (scanId <= 0) {
      throw const ApiException('Invalid scan ID.', 400);
    }

    final requestEpoch = _sessionEpoch;

    HttpClientRequest? activeRequest;
    StreamIterator<List<int>>? reader;

    void checkSession() {
      if (requestEpoch != _sessionEpoch) {
        throw const ApiException('Session changed. Please try again.', 409);
      }
    }

    try {
      final request = await _http
          .getUrl(_baseUri.resolve('/api/scans/$scanId/image'))
          .timeout(const Duration(seconds: 20));

      activeRequest = request;
      checkSession();

      request.followRedirects = false;

      request.headers.set(HttpHeaders.acceptHeader, 'image/jpeg, image/png');

      request.headers.set(HttpHeaders.cacheControlHeader, 'no-store');

      request.cookies.add(Cookie('session', sessionAtStart));

      final response = await request.close().timeout(
        const Duration(seconds: 30),
      );

      final iterator = StreamIterator<List<int>>(response);
      reader = iterator;

      checkSession();

      if (response.statusCode == 401) {
        _clearSession();

        throw const ApiException('Please login first.', 401);
      }

      if (response.statusCode != 200) {
        throw ApiException('Saved image is unavailable.', response.statusCode);
      }

      final mimeType = response.headers.contentType?.mimeType;

      if (mimeType != 'image/jpeg' && mimeType != 'image/png') {
        throw const ApiException('Unsupported saved image format.');
      }

      if (response.contentLength > SelectedLeafImage.maxBytes) {
        throw const ApiException('Saved image exceeds the size limit.');
      }

      final bytes = BytesBuilder(copy: false);
      final stopwatch = Stopwatch()..start();

      while (true) {
        final remaining = const Duration(seconds: 30) - stopwatch.elapsed;

        if (remaining <= Duration.zero) {
          throw TimeoutException('Image download timed out.');
        }

        final available = await iterator.moveNext().timeout(remaining);

        checkSession();

        if (!available) break;

        final chunk = iterator.current;

        if (bytes.length + chunk.length > SelectedLeafImage.maxBytes) {
          throw const ApiException('Saved image exceeds the size limit.');
        }

        bytes.add(chunk);
      }

      checkSession();

      final image = SelectedLeafImage.fromBytes(bytes.takeBytes());

      if (image.contentType != mimeType) {
        throw const ApiException('Invalid saved image content.');
      }

      await iterator.cancel();
      reader = null;

      checkSession();

      return image;
    } on TimeoutException {
      activeRequest?.abort();

      throw const ApiException('Image download timed out.');
    } on ApiException {
      activeRequest?.abort();
      rethrow;
    } on FormatException {
      activeRequest?.abort();

      throw const ApiException('Invalid saved image.');
    } on Exception {
      activeRequest?.abort();

      throw const ApiException('Unable to load saved image.');
    } finally {
      try {
        if (reader != null) {
          await reader.cancel();
        }
      } on Exception {
        // Do not replace the original request result.
      }
    }
  }

  Future<void> logout() async {
    final logoutEpoch = ++_sessionEpoch;

    try {
      if (_session != null) {
        await _request('POST', '/api/logout');
      }
    } finally {
      if (_sessionEpoch == logoutEpoch) {
        _clearSession();
      }
    }
  }

  void dispose() {
    _clearSession();
    _http.close(force: true);
  }
}
