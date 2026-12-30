import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../constants/app_constants.dart';
import '../storage/token_storage.dart';

/// Structured error mapped from Laravel REST API responses or transport failures.
class ApiException implements Exception {
  ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
    this.isNetworkError = false,
  });

  final String message;
  final int? statusCode;
  final Map<String, List<String>> fieldErrors;
  final bool isNetworkError;

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound => statusCode == 404;
  bool get isConflict => statusCode == 409;
  bool get isValidation => statusCode == 422;
  bool get isRateLimited => statusCode == 429;

  String? firstFieldError(String field) {
    final errors = fieldErrors[field];
    if (errors == null || errors.isEmpty) return null;
    return errors.first;
  }

  String get displayMessage {
    if (fieldErrors.isNotEmpty) {
      final firstEntry = fieldErrors.values.first;
      if (firstEntry.isNotEmpty) {
        return firstEntry.first;
      }
    }
    return message;
  }

  @override
  String toString() => 'ApiException($statusCode): $displayMessage';
}

/// Pagination metadata returned by Laravel paginate endpoints.
class PaginationMeta {
  const PaginationMeta({
    required this.currentPage,
    required this.perPage,
    required this.total,
    required this.lastPage,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const PaginationMeta(
        currentPage: 1,
        perPage: 15,
        total: 0,
        lastPage: 1,
      );
    }
    return PaginationMeta(
      currentPage: _toInt(json['current_page'], 1),
      perPage: _toInt(json['per_page'], 15),
      total: _toInt(json['total'], 0),
      lastPage: _toInt(json['last_page'], 1),
    );
  }

  final int currentPage;
  final int perPage;
  final int total;
  final int lastPage;

  bool get hasMore => currentPage < lastPage;
}

class PaginatedResult<T> {
  const PaginatedResult({
    required this.items,
    required this.meta,
  });

  final List<T> items;
  final PaginationMeta meta;
}

class MultipartUploadFile {
  const MultipartUploadFile({
    required this.field,
    required this.filename,
    required this.bytes,
    this.contentType,
  });

  final String field;
  final String filename;
  final Uint8List bytes;
  final String? contentType;
}

/// Lightweight cancellation token for aborting stale requests cleanly after unmount.
class CancelToken {
  bool _cancelled = false;
  bool get isCancelled => _cancelled;
  void cancel() {
    _cancelled = true;
  }
}

/// Centralized REST HTTP client for VetClinic.io `/api/v1`.
///
/// - Injects `Accept: application/json` and Bearer auth from [TokenStorage]
/// - Maps Laravel `{ success, message, data, meta, errors }` envelopes
/// - Never logs tokens, passwords, or device push secrets
/// - Supports safe-GET retry (at most 1 retry on transient transport errors)
class VetApiClient {
  VetApiClient({
    required TokenStorage tokenStorage,
    http.Client? httpClient,
    String? baseUrl,
    Duration? timeout,
    VoidCallback? onUnauthorized,
  })  : _tokenStorage = tokenStorage,
        _httpClient = httpClient ?? http.Client(),
        _baseUrl = _normalizeBaseUrl(baseUrl ?? AppConstants.apiBaseUrl),
        _timeout = timeout ?? AppConstants.apiTimeout,
        _onUnauthorized = onUnauthorized;

  final TokenStorage _tokenStorage;
  final http.Client _httpClient;
  final String _baseUrl;
  final Duration _timeout;
  VoidCallback? _onUnauthorized;

  String get baseUrl => _baseUrl;

  void setUnauthorizedHandler(VoidCallback? handler) {
    _onUnauthorized = handler;
  }

  static String _normalizeBaseUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  Uri buildUri(String path, [Map<String, dynamic>? query]) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final uri = Uri.parse('$_baseUrl$cleanPath');
    if (query == null || query.isEmpty) return uri;

    final filtered = <String, String>{};
    query.forEach((key, value) {
      if (value != null && value.toString().isNotEmpty) {
        filtered[key] = value.toString();
      }
    });
    return uri.replace(
      queryParameters: {
        ...uri.queryParameters,
        ...filtered,
      },
    );
  }

  /// Resolves relative storage/API media URLs (`/api/v1/...`, `/storage/...`) or local dev
  /// localhost URLs into an origin reachable by Android emulators, physical devices, and Web.
  String? resolveMediaUrl(String? url) {
    if (url == null || url.trim().isEmpty) return null;
    final trimmed = url.trim();
    final parsedBase = Uri.parse(_baseUrl);
    final origin =
        '${parsedBase.scheme}://${parsedBase.host}${parsedBase.hasPort ? ':${parsedBase.port}' : ''}';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      final uri = Uri.tryParse(trimmed);
      if (uri != null &&
          (uri.host == 'localhost' ||
              uri.host == '127.0.0.1' ||
              uri.host == '10.0.2.2') &&
          (uri.host != parsedBase.host || uri.port != parsedBase.port)) {
        return Uri(
          scheme: parsedBase.scheme,
          host: parsedBase.host,
          port: parsedBase.hasPort ? parsedBase.port : null,
          path: uri.path,
          query: uri.hasQuery ? uri.query : null,
        ).toString();
      }
      return trimmed;
    }
    if (trimmed.startsWith('/')) {
      return '$origin$trimmed';
    }
    return '$origin/$trimmed';
  }

  Future<Map<String, String>> _buildHeaders({
    bool includeAuth = true,
    bool jsonContent = true,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
    };
    if (jsonContent) {
      headers['Content-Type'] = 'application/json';
    }
    if (includeAuth) {
      final token = await _tokenStorage.readToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? query,
    bool auth = true,
    CancelToken? cancelToken,
  }) {
    return _sendJson(
      method: 'GET',
      path: path,
      query: query,
      auth: auth,
      retrySafeGet: true,
      cancelToken: cancelToken,
    );
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? query,
    bool auth = true,
    CancelToken? cancelToken,
  }) {
    return _sendJson(
      method: 'POST',
      path: path,
      body: body,
      query: query,
      auth: auth,
      cancelToken: cancelToken,
    );
  }

  Future<Map<String, dynamic>> putJson(
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
    CancelToken? cancelToken,
  }) {
    return _sendJson(
      method: 'PUT',
      path: path,
      body: body,
      auth: auth,
      cancelToken: cancelToken,
    );
  }

  Future<Map<String, dynamic>> patchJson(
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
    CancelToken? cancelToken,
  }) {
    return _sendJson(
      method: 'PATCH',
      path: path,
      body: body,
      auth: auth,
      cancelToken: cancelToken,
    );
  }

  Future<Map<String, dynamic>> deleteJson(
    String path, {
    Map<String, dynamic>? body,
    bool auth = true,
    CancelToken? cancelToken,
  }) {
    return _sendJson(
      method: 'DELETE',
      path: path,
      body: body,
      auth: auth,
      cancelToken: cancelToken,
    );
  }

  /// Sends a multipart form request. Uses `POST` + `_method` override when [overrideMethod]
  /// is `'PUT'` because PHP/Laravel only parses `multipart/form-data` bodies reliably on POST.
  Future<Map<String, dynamic>> sendMultipart(
    String path, {
    String? overrideMethod,
    Map<String, String> fields = const {},
    List<MultipartUploadFile> files = const [],
    bool auth = true,
    CancelToken? cancelToken,
  }) async {
    _checkCancelled(cancelToken);
    final uri = buildUri(path);
    final headers = await _buildHeaders(includeAuth: auth, jsonContent: false);
    final request = http.MultipartRequest('POST', uri);
    request.headers.addAll(headers);
    if (overrideMethod != null && overrideMethod.isNotEmpty) {
      request.fields['_method'] = overrideMethod;
    }
    request.fields.addAll(fields);
    for (final file in files) {
      request.files.add(
        http.MultipartFile.fromBytes(
          file.field,
          file.bytes,
          filename: file.filename,
        ),
      );
    }

    try {
      final streamed = await _httpClient.send(request).timeout(_timeout);
      _checkCancelled(cancelToken);
      final response = await http.Response.fromStream(streamed);
      final decoded = await _decodeEnvelope(response, authUsed: auth);
      return decoded;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(
        message: 'Koneksi ke server melebihi batas waktu. Silakan coba lagi.',
        isNetworkError: true,
      );
    } on SocketException {
      throw ApiException(
        message:
            'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
        isNetworkError: true,
      );
    } on http.ClientException {
      throw ApiException(
        message: 'Gagal mengirim data ke server.',
        isNetworkError: true,
      );
    }
  }

  /// Authenticated binary download (e.g. private medical attachments),
  /// passing `Authorization: Bearer` in header instead of query URL.
  Future<Uint8List> getBytes(
    String pathOrUrl, {
    CancelToken? cancelToken,
  }) async {
    _checkCancelled(cancelToken);
    final uri = pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')
        ? Uri.parse(pathOrUrl)
        : buildUri(pathOrUrl);
    final headers = await _buildHeaders(includeAuth: true, jsonContent: false);
    headers['Accept'] = '*/*';

    try {
      final response =
          await _httpClient.get(uri, headers: headers).timeout(_timeout);
      _checkCancelled(cancelToken);
      if (response.statusCode == 401) {
        await _handleUnauthorized(authUsed: true);
        throw ApiException(
          statusCode: 401,
          message: 'Sesi Anda telah berakhir. Silakan masuk kembali.',
        );
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw _mapErrorResponse(response);
      }
      return response.bodyBytes;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException(
        message: 'Pengunduhan dokumen melebihi batas waktu.',
        isNetworkError: true,
      );
    } on SocketException {
      throw ApiException(
        message: 'Tidak ada koneksi internet untuk mengunduh dokumen.',
        isNetworkError: true,
      );
    } on http.ClientException {
      throw ApiException(
        message: 'Gagal mengunduh dokumen dari server.',
        isNetworkError: true,
      );
    }
  }

  Future<Map<String, dynamic>> _sendJson({
    required String method,
    required String path,
    Map<String, dynamic>? body,
    Map<String, dynamic>? query,
    required bool auth,
    bool retrySafeGet = false,
    CancelToken? cancelToken,
  }) async {
    _checkCancelled(cancelToken);
    final uri = buildUri(path, query);
    final headers = await _buildHeaders(includeAuth: auth, jsonContent: true);
    final encodedBody = body == null ? null : jsonEncode(body);

    final maxAttempts = retrySafeGet ? 2 : 1;
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      _checkCancelled(cancelToken);
      try {
        late http.Response response;
        switch (method) {
          case 'GET':
            response =
                await _httpClient.get(uri, headers: headers).timeout(_timeout);
            break;
          case 'POST':
            response = await _httpClient
                .post(uri, headers: headers, body: encodedBody)
                .timeout(_timeout);
            break;
          case 'PUT':
            response = await _httpClient
                .put(uri, headers: headers, body: encodedBody)
                .timeout(_timeout);
            break;
          case 'PATCH':
            response = await _httpClient
                .patch(uri, headers: headers, body: encodedBody)
                .timeout(_timeout);
            break;
          case 'DELETE':
            response = await _httpClient
                .delete(uri, headers: headers, body: encodedBody)
                .timeout(_timeout);
            break;
          default:
            throw UnsupportedError('Unsupported HTTP method: $method');
        }
        _checkCancelled(cancelToken);
        final decoded = await _decodeEnvelope(response, authUsed: auth);
        return decoded;
      } on ApiException {
        rethrow;
      } on TimeoutException {
        if (attempt + 1 < maxAttempts) {
          await Future<void>.delayed(const Duration(milliseconds: 250));
          continue;
        }
        throw ApiException(
          message:
              'Permintaan ke server melebihi batas waktu. Periksa koneksi Anda.',
          isNetworkError: true,
        );
      } on SocketException {
        if (attempt + 1 < maxAttempts) {
          await Future<void>.delayed(const Duration(milliseconds: 250));
          continue;
        }
        throw ApiException(
          message:
              'Tidak dapat terhubung ke server API. Pastikan jaringan tersedia.',
          isNetworkError: true,
        );
      } on http.ClientException {
        if (attempt + 1 < maxAttempts) {
          await Future<void>.delayed(const Duration(milliseconds: 250));
          continue;
        }
        throw ApiException(
          message: 'Koneksi jaringan gagal saat menghubungi server.',
          isNetworkError: true,
        );
      }
    }

    throw ApiException(
      message: 'Permintaan gagal diproses.',
      isNetworkError: true,
    );
  }

  Future<Map<String, dynamic>> _decodeEnvelope(
    http.Response response, {
    required bool authUsed,
  }) async {
    if (response.statusCode == 401) {
      await _handleUnauthorized(authUsed: authUsed);
    }

    Map<String, dynamic> decoded = {};
    if (response.body.trim().isNotEmpty) {
      try {
        final raw = jsonDecode(response.body);
        if (raw is Map<String, dynamic>) {
          decoded = raw;
        }
      } catch (_) {
        // Non-JSON error body handled below by status code.
      }
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] == false) {
      throw _mapErrorResponse(response, decoded: decoded);
    }

    return decoded;
  }

  Future<void> _handleUnauthorized({required bool authUsed}) async {
    if (!authUsed) return;
    await _tokenStorage.deleteToken();
    _onUnauthorized?.call();
  }

  ApiException _mapErrorResponse(
    http.Response response, {
    Map<String, dynamic>? decoded,
  }) {
    final map = decoded ?? _tryDecodeMap(response.body);
    final rawErrors = map['errors'];
    final fieldErrors = <String, List<String>>{};
    if (rawErrors is Map) {
      rawErrors.forEach((key, value) {
        if (value is List) {
          fieldErrors[key.toString()] =
              value.map((e) => e.toString()).toList(growable: false);
        } else if (value != null) {
          fieldErrors[key.toString()] = [value.toString()];
        }
      });
    }

    String message = (map['message'] ?? '').toString().trim();
    if (message.isEmpty) {
      switch (response.statusCode) {
        case 401:
          message = 'Sesi login tidak valid atau telah kedaluwarsa.';
          break;
        case 403:
          message = 'Anda tidak memiliki izin untuk mengakses data ini.';
          break;
        case 404:
          message = 'Data yang diminta tidak ditemukan.';
          break;
        case 409:
          message = 'Terjadi konflik status atau jadwal pada server.';
          break;
        case 422:
          message = fieldErrors.isNotEmpty
              ? fieldErrors.values.first.first
              : 'Data yang dikirim belum valid.';
          break;
        case 429:
          message = 'Terlalu banyak percobaan. Silakan tunggu beberapa saat.';
          break;
        default:
          message = response.statusCode >= 500
              ? 'Terjadi kesalahan pada server (${response.statusCode}).'
              : 'Permintaan gagal (${response.statusCode}).';
      }
    }

    return ApiException(
      statusCode: response.statusCode,
      message: message,
      fieldErrors: fieldErrors,
    );
  }

  Map<String, dynamic> _tryDecodeMap(String body) {
    if (body.trim().isEmpty) return {};
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return {};
  }

  void _checkCancelled(CancelToken? token) {
    if (token != null && token.isCancelled) {
      throw ApiException(message: 'Permintaan dibatalkan.', isNetworkError: false);
    }
  }
}

int _toInt(dynamic value, int fallback) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

