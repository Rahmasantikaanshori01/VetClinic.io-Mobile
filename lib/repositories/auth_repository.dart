import 'dart:typed_data';

import '../core/network/api_client.dart';
import '../core/storage/token_storage.dart';
import '../models/models.dart';

class AuthRepository {
  AuthRepository({
    required VetApiClient apiClient,
    required TokenStorage tokenStorage,
  })  : _api = apiClient,
        _tokenStorage = tokenStorage;

  final VetApiClient _api;
  final TokenStorage _tokenStorage;

  Future<bool> hasStoredToken() async {
    final token = await _tokenStorage.readToken();
    return token != null && token.isNotEmpty;
  }

  Future<AuthUser> login({
    required String email,
    required String password,
    String? twoFactorCode,
    String deviceName = 'vetclinic-mobile',
  }) async {
    final body = <String, dynamic>{
      'email': email.trim(),
      'password': password,
      'expected_role': 'pet-owner',
      'device_name': deviceName,
      if (twoFactorCode != null && twoFactorCode.trim().isNotEmpty)
        'two_factor_code': twoFactorCode.trim(),
    };

    final res = await _api.postJson('/auth/login', body: body, auth: false);
    final data = _asDataMap(res['data']);
    final token = (data['token'] ?? '').toString();
    if (token.isEmpty) {
      throw ApiException(message: 'Token autentikasi tidak diterima dari server.');
    }

    final user = AuthUser.fromJson(
      _asDataMap(data['user']),
      resolveMediaUrl: _api.resolveMediaUrl,
    );
    if (!user.isPetOwner) {
      throw ApiException(
        statusCode: 403,
        message: 'Akun ini bukan akun Pet Owner. Gunakan portal web untuk staf/dokter.',
      );
    }

    await _tokenStorage.writeToken(token);
    return user;
  }

  Future<AuthSessionResult> register({
    required String name,
    required String email,
    required String phone,
    String? address,
    required String password,
    required String passwordConfirmation,
    String deviceName = 'vetclinic-mobile',
  }) async {
    final body = <String, dynamic>{
      'name': name.trim(),
      'email': email.trim(),
      'phone': phone.trim(),
      if (address != null && address.trim().isNotEmpty)
        'address': address.trim(),
      'password': password,
      'password_confirmation': passwordConfirmation,
      'device_name': deviceName,
    };

    final res = await _api.postJson('/auth/register', body: body, auth: false);
    final data = _asDataMap(res['data']);
    final token = (data['token'] ?? '').toString();
    if (token.isEmpty) {
      throw ApiException(message: 'Registrasi gagal: token tidak diterima.');
    }

    await _tokenStorage.writeToken(token);
    final user = AuthUser.fromJson(
      _asDataMap(data['user']),
      resolveMediaUrl: _api.resolveMediaUrl,
    );
    final rawVerif = data['email_verification'];
    final emailVerif = rawVerif is Map
        ? EmailVerificationDispatchResult.fromJson(
            rawVerif.map((k, v) => MapEntry(k.toString(), v)),
            message: (res['message'] ?? '').toString(),
          )
        : null;
    return AuthSessionResult(
      user: user,
      pendingWalkinClaim: data['pending_walkin_claim'] == true,
      emailVerification: emailVerif,
    );
  }

  Future<EmailVerificationDispatchResult> resendEmailVerification() async {
    final res = await _api.postJson('/auth/email/resend');
    return EmailVerificationDispatchResult.fromJson(
      _asDataMap(res['data']),
      message: (res['message'] ?? '').toString(),
    );
  }

  Future<AuthUser> verifyEmail(String token) async {
    final res = await _api.postJson(
      '/auth/email/verify',
      body: {'token': token.trim()},
      auth: false,
    );
    final data = _asDataMap(res['data']);
    return AuthUser.fromJson(
      _asDataMap(data['user']),
      resolveMediaUrl: _api.resolveMediaUrl,
    );
  }

  Future<String> claimWalkinProfile(String code) async {
    final res = await _api.postJson(
      '/auth/claim-walkin-profile',
      body: {'code': code.trim()},
    );
    return (res['message'] ?? 'Profil walk-in berhasil ditautkan.').toString();
  }

  Future<String> forgotPassword(String email) async {
    final res = await _api.postJson(
      '/auth/forgot-password',
      body: {'email': email.trim()},
      auth: false,
    );
    return (res['message'] ?? 'Instruksi reset kata sandi telah dikirim.')
        .toString();
  }

  Future<String> resetPassword({
    required String email,
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    final res = await _api.postJson(
      '/auth/reset-password',
      body: {
        'email': email.trim(),
        'token': token.trim(),
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      auth: false,
    );
    return (res['message'] ?? 'Kata sandi berhasil diatur ulang.').toString();
  }

  Future<AuthUser> me() async {
    final res = await _api.getJson('/auth/me');
    final user = AuthUser.fromJson(
      _asDataMap(res['data']),
      resolveMediaUrl: _api.resolveMediaUrl,
    );
    if (!user.isPetOwner) {
      await _tokenStorage.deleteToken();
      throw ApiException(
        statusCode: 403,
        message: 'Aplikasi mobile hanya mendukung akun Pet Owner.',
      );
    }
    return user;
  }

  Future<AuthUser> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? address,
    UserPreferences? preferences,
    MultipartUploadFile? avatarFile,
  }) async {
    if (avatarFile != null) {
      final fields = <String, String>{};
      if (name != null) fields['name'] = name.trim();
      if (email != null) fields['email'] = email.trim();
      if (phone != null) fields['phone'] = phone.trim();
      if (address != null) fields['address'] = address.trim();
      final normalizedAvatar = MultipartUploadFile(
        field: avatarFile.field,
        filename: _normalizeImageFilename(avatarFile.filename, avatarFile.bytes),
        bytes: avatarFile.bytes,
        contentType: avatarFile.contentType,
      );
      final res = await _api.sendMultipart(
        '/auth/profile',
        overrideMethod: 'PUT',
        fields: fields,
        files: [normalizedAvatar],
      );
      return AuthUser.fromJson(
        _asDataMap(res['data']),
        resolveMediaUrl: _api.resolveMediaUrl,
      );
    }

    final body = <String, dynamic>{
      if (name != null) 'name': name.trim(),
      if (email != null) 'email': email.trim(),
      if (phone != null) 'phone': phone.trim(),
      if (address != null) 'address': address.trim(),
      if (preferences != null) 'preferences': preferences.toJson(),
    };
    final res = await _api.putJson('/auth/profile', body: body);
    return AuthUser.fromJson(
      _asDataMap(res['data']),
      resolveMediaUrl: _api.resolveMediaUrl,
    );
  }

  Future<String> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    final res = await _api.putJson(
      '/auth/password',
      body: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPasswordConfirmation,
      },
    );
    return (res['message'] ?? 'Kata sandi berhasil diperbarui.').toString();
  }

  Future<void> logout() async {
    try {
      final hasToken = await hasStoredToken();
      if (hasToken) {
        await _api.postJson('/auth/logout');
      }
    } finally {
      await _tokenStorage.deleteToken();
    }
  }

  Future<String> logoutOtherSessions() async {
    final res = await _api.postJson('/auth/logout-other-sessions');
    return (res['message'] ?? 'Sesi perangkat lain berhasil diakhiri.')
        .toString();
  }

  Map<String, dynamic> _asDataMap(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v));
    }
    return {};
  }

  String _normalizeImageFilename(String filename, Uint8List bytes) {
    final trimmed = filename.trim();
    final lower = trimmed.toLowerCase();
    if (lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp')) {
      return trimmed;
    }
    if (bytes.length >= 4 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'avatar.png';
    }
    if (bytes.length >= 12 &&
        bytes[0] == 0x52 &&
        bytes[1] == 0x49 &&
        bytes[2] == 0x46 &&
        bytes[3] == 0x46 &&
        bytes[8] == 0x57 &&
        bytes[9] == 0x45 &&
        bytes[10] == 0x42 &&
        bytes[11] == 0x50) {
      return 'avatar.webp';
    }
    return 'avatar.jpg';
  }
}

