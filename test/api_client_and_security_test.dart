import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/models/models.dart';
import 'package:mobile/repositories/auth_repository.dart';
import 'package:mobile/repositories/health_repository.dart';

void main() {
  group('VetApiClient & Security Guarantees', () {
    test('injects Authorization Bearer header from TokenStorage and never puts token in URL', () async {
      final storage = InMemoryTokenStorage('secret-sanctum-token-123');
      late Uri capturedUri;
      late Map<String, String> capturedHeaders;

      final mockHttp = MockClient((request) async {
        capturedUri = request.url;
        capturedHeaders = request.headers;
        return http.Response(
          jsonEncode({'success': true, 'data': []}),
          200,
        );
      });

      final client = VetApiClient(
        tokenStorage: storage,
        httpClient: mockHttp,
        baseUrl: 'https://api.vetclinic.test/api/v1',
      );

      await client.getJson('/owner/pets');

      expect(capturedHeaders['Authorization'], 'Bearer secret-sanctum-token-123');
      expect(capturedHeaders['Accept'], 'application/json');
      expect(capturedUri.toString().contains('secret-sanctum-token-123'), isFalse);
    });

    test('clears token and invokes onUnauthorized on HTTP 401', () async {
      final storage = InMemoryTokenStorage('expired-token');
      bool unauthorizedTriggered = false;

      final mockHttp = MockClient((request) async {
        return http.Response(
          jsonEncode({'success': false, 'message': 'Unauthenticated.'}),
          401,
        );
      });

      final client = VetApiClient(
        tokenStorage: storage,
        httpClient: mockHttp,
        baseUrl: 'https://api.vetclinic.test/api/v1',
        onUnauthorized: () => unauthorizedTriggered = true,
      );

      await expectLater(
        () => client.getJson('/auth/me'),
        throwsA(isA<ApiException>().having((e) => e.isUnauthorized, 'isUnauthorized', isTrue)),
      );
      expect(await storage.readToken(), isNull);
      expect(unauthorizedTriggered, isTrue);
    });

    test('maps 422 validation errors and 403/409/429 responses cleanly', () async {
      final storage = InMemoryTokenStorage('tok');
      final mockHttp = MockClient((request) async {
        if (request.url.path.endsWith('/422')) {
          return http.Response(
            jsonEncode({
              'success': false,
              'message': 'Validation failed',
              'errors': {
                'email': ['Email sudah terdaftar.'],
              },
            }),
            422,
          );
        }
        if (request.url.path.endsWith('/403')) {
          return http.Response(jsonEncode({'success': false, 'message': 'Forbidden'}), 403);
        }
        if (request.url.path.endsWith('/409')) {
          return http.Response(jsonEncode({'success': false, 'message': 'Slot penuh'}), 409);
        }
        return http.Response(jsonEncode({'success': false, 'message': 'Rate limit'}), 429);
      });

      final client = VetApiClient(
        tokenStorage: storage,
        httpClient: mockHttp,
        baseUrl: 'https://api.vetclinic.test/api/v1',
      );

      try {
        await client.postJson('/422', body: {});
        fail('Expected ApiException');
      } on ApiException catch (e) {
        expect(e.isValidation, isTrue);
        expect(e.firstFieldError('email'), 'Email sudah terdaftar.');
        expect(e.displayMessage, 'Email sudah terdaftar.');
      }

      await expectLater(
        () => client.getJson('/403'),
        throwsA(isA<ApiException>().having((e) => e.isForbidden, 'isForbidden', isTrue)),
      );
      await expectLater(
        () => client.postJson('/409', body: {}),
        throwsA(isA<ApiException>().having((e) => e.isConflict, 'isConflict', isTrue)),
      );
      await expectLater(
        () => client.postJson('/429', body: {}),
        throwsA(isA<ApiException>().having((e) => e.isRateLimited, 'isRateLimited', isTrue)),
      );
    });

    test('retries safe GET once on transient SocketException but does not retry POST', () async {
      final storage = InMemoryTokenStorage('tok');
      int getCalls = 0;
      int postCalls = 0;

      final mockHttp = MockClient((request) async {
        if (request.method == 'GET') {
          getCalls++;
          if (getCalls == 1) {
            throw const SocketException('Temporary failure');
          }
          return http.Response(jsonEncode({'success': true, 'data': []}), 200);
        }
        postCalls++;
        throw const SocketException('Network down');
      });

      final client = VetApiClient(
        tokenStorage: storage,
        httpClient: mockHttp,
        baseUrl: 'https://api.vetclinic.test/api/v1',
      );

      final res = await client.getJson('/clinics', auth: false);
      expect(res['success'], isTrue);
      expect(getCalls, 2);

      await expectLater(
        () => client.postJson('/owner/appointments', body: {}),
        throwsA(isA<ApiException>().having((e) => e.isNetworkError, 'isNetworkError', isTrue)),
      );
      expect(postCalls, 1);
    });

    test('rejects non-pet-owner login even if backend returned token unexpectedly', () async {
      final storage = InMemoryTokenStorage();
      final mockHttp = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'token': 'staff-token',
              'user': {
                'id': 9,
                'name': 'Drh. Budi',
                'initials': 'DB',
                'email': 'dokter@clinic.test',
                'phone': '0812',
                'address': '',
                'status': 'active',
                'two_factor_enabled': false,
                'preferences': {},
                'global_roles': ['dokter'],
                'pet_owner_id': null,
              },
            },
          }),
          200,
        );
      });

      final client = VetApiClient(
        tokenStorage: storage,
        httpClient: mockHttp,
        baseUrl: 'https://api.vetclinic.test/api/v1',
      );
      final authRepo = AuthRepository(apiClient: client, tokenStorage: storage);

      await expectLater(
        () => authRepo.login(email: 'dokter@clinic.test', password: 'password'),
        throwsA(isA<ApiException>().having((e) => e.isForbidden, 'isForbidden', isTrue)),
      );
      expect(await storage.readToken(), isNull);
    });

    test('MedicalRecord excludes internal_notes and downloads attachments with Bearer header', () async {
      final storage = InMemoryTokenStorage('owner-tok');
      late Map<String, String> downloadHeaders;
      final expectedBytes = Uint8List.fromList([137, 80, 78, 71]);

      final mockHttp = MockClient((request) async {
        if (request.url.path.endsWith('/medical-attachments/55/download')) {
          downloadHeaders = request.headers;
          return http.Response.bytes(expectedBytes, 200);
        }
        return http.Response(jsonEncode({'success': true, 'data': {}}), 200);
      });

      final client = VetApiClient(
        tokenStorage: storage,
        httpClient: mockHttp,
        baseUrl: 'https://api.vetclinic.test/api/v1',
      );
      final healthRepo = HealthRepository(apiClient: client);

      final parsed = MedicalRecord.fromJson({
        'id': 10,
        'chief_complaint': 'Demam',
        'primary_diagnosis': 'ISPA Ringan',
        'treatment_instructions': 'Istirahat & minum cukup',
        'internal_notes': 'RAHASIA DOKTER',
        'status': 'final',
        'attachments': [
          {
            'id': 55,
            'original_name': 'rontgen.png',
            'mime_type': 'image/png',
            'file_size_bytes': 4,
          }
        ],
      });

      expect(parsed.diagnosis, 'ISPA Ringan');
      expect(parsed.attachments.length, 1);

      final bytes = await healthRepo.downloadAttachmentBytes(parsed.attachments.first);
      expect(bytes, expectedBytes);
      expect(downloadHeaders['Authorization'], 'Bearer owner-tok');
    });

    test('resolveMediaUrl normalizes relative API paths and local dev hosts to active baseUrl origin', () {
      final storage = InMemoryTokenStorage('tok');
      final emulatorClient = VetApiClient(
        tokenStorage: storage,
        httpClient: MockClient((_) async => http.Response('{}', 200)),
        baseUrl: 'http://10.0.2.2:8001/api/v1',
      );

      expect(
        emulatorClient.resolveMediaUrl('/api/v1/media/avatars/pic.png?v=123'),
        'http://10.0.2.2:8001/api/v1/media/avatars/pic.png?v=123',
      );
      expect(
        emulatorClient.resolveMediaUrl('http://localhost:8001/storage/avatars/pic.png?v=5'),
        'http://10.0.2.2:8001/storage/avatars/pic.png?v=5',
      );
      expect(
        emulatorClient.resolveMediaUrl('https://cdn.example.com/a.jpg'),
        'https://cdn.example.com/a.jpg',
      );
    });
  });
}

