import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/repositories/auth_repository.dart';
import 'package:mobile/repositories/billing_repository.dart';
import 'package:mobile/repositories/clinic_booking_repository.dart';
import 'package:mobile/repositories/engagement_repository.dart';
import 'package:mobile/repositories/health_repository.dart';
import 'package:mobile/repositories/pet_repository.dart';

void main() {
  late InMemoryTokenStorage storage;
  late VetApiClient api;

  Map<String, dynamic> ownerUserJson() => {
        'id': 7,
        'name': 'Rahma Owner',
        'initials': 'RO',
        'email': 'rahma@owner.test',
        'phone': '08123456789',
        'address': 'Jl. Merpati No. 1',
        'status': 'active',
        'two_factor_enabled': false,
        'preferences': {
          'theme': 'light',
          'notifications': {'booking': true, 'payment': true},
          'privacy': {'share_medical_records': true, 'ai_context': true},
        },
        'global_roles': ['pet-owner'],
        'pet_owner_id': 21,
      };

  setUp(() {
    storage = InMemoryTokenStorage('pet-owner-token');
  });

  test('AuthRepository handles login, register walk-in claim, profile update, password & logout', () async {
    final calls = <String>[];
    final mockHttp = MockClient((request) async {
      calls.add('${request.method} ${request.url.path}');
      if (request.url.path.endsWith('/auth/login')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {'token': 'new-token', 'user': ownerUserJson()},
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/auth/register')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'token': 'reg-token',
              'pending_walkin_claim': true,
              'user': ownerUserJson(),
            },
          }),
          201,
        );
      }
      if (request.url.path.endsWith('/auth/claim-walkin-profile')) {
        return http.Response(
          jsonEncode({'success': true, 'message': 'Profil walk-in berhasil diklaim.'}),
          200,
        );
      }
      if (request.url.path.endsWith('/auth/password')) {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body.containsKey('current_password'), isTrue);
        expect(body.containsKey('new_password'), isTrue);
        expect(body.containsKey('new_password_confirmation'), isTrue);
        return http.Response(
          jsonEncode({'success': true, 'message': 'Password diperbarui.'}),
          200,
        );
      }
      if (request.url.path.endsWith('/auth/profile') && request.method == 'POST') {
        expect(request.headers['Authorization'], startsWith('Bearer '));
        final decodedBody = utf8.decode(request.bodyBytes, allowMalformed: true);
        expect(decodedBody, contains('filename="avatar.png"'));
        expect(decodedBody, contains('name="_method"'));
        final updated = ownerUserJson()
          ..['name'] = 'Rahma Avatar'
          ..['avatar_url'] = '/api/v1/media/avatars/new-pic.png?v=999';
        return http.Response(
          jsonEncode({'success': true, 'data': updated}),
          200,
        );
      }
      if (request.url.path.endsWith('/auth/logout')) {
        return http.Response(jsonEncode({'success': true, 'message': 'Logged out'}), 200);
      }
      if (request.url.path.endsWith('/auth/email/resend')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Token verifikasi dibuat (SMTP belum dikonfigurasi).',
            'data': {
              'email_verified': false,
              'smtp_configured': false,
              'mail_status': 'smtp_not_configured',
              'expires_at': '2026-12-28T13:00:00Z',
            },
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/auth/email/verify')) {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(body['token'], 'sample-token');
        final verifiedUser = ownerUserJson()..['email_verified_at'] = '2026-12-28T12:00:00Z';
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Email berhasil diverifikasi.',
            'data': {'user': verifiedUser},
          }),
          200,
        );
      }
      return http.Response(jsonEncode({'success': true, 'data': ownerUserJson()}), 200);
    });

    api = VetApiClient(tokenStorage: storage, httpClient: mockHttp);
    final repo = AuthRepository(apiClient: api, tokenStorage: storage);

    final reg = await repo.register(
      name: 'Rahma',
      email: 'rahma@owner.test',
      phone: '0812',
      password: 'password123',
      passwordConfirmation: 'password123',
    );
    expect(reg.pendingWalkinClaim, isTrue);
    expect(await storage.readToken(), 'reg-token');

    final claimMsg = await repo.claimWalkinProfile('654321');
    expect(claimMsg, contains('diklaim'));

    final passMsg = await repo.changePassword(
      currentPassword: 'old',
      newPassword: 'newpassword1',
      newPasswordConfirmation: 'newpassword1',
    );
    expect(passMsg, contains('diperbarui'));

    final resend = await repo.resendEmailVerification();
    expect(resend.smtpConfigured, isFalse);
    expect(resend.mailStatus, 'smtp_not_configured');
    expect(resend.expiresAt, '2026-12-28T13:00:00Z');

    final verified = await repo.verifyEmail('sample-token');
    expect(verified.isEmailVerified, isTrue);

    final updatedWithAvatar = await repo.updateProfile(
      name: 'Rahma Avatar',
      avatarFile: MultipartUploadFile(
        field: 'avatar',
        filename: 'picked_photo',
        bytes: Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
      ),
    );
    expect(updatedWithAvatar.avatarUrl, endsWith('/api/v1/media/avatars/new-pic.png?v=999'));
    expect(calls, contains('POST /api/v1/auth/profile'));

    await repo.logout();
    expect(await storage.readToken(), isNull);
    expect(calls, containsAll([
      'POST /api/v1/auth/register',
      'POST /api/v1/auth/email/resend',
      'POST /api/v1/auth/email/verify',
      'POST /api/v1/auth/logout',
    ]));
  });

  test('PetRepository supports fetchPets, multipart create/update with _method=PUT, delete & consent', () async {
    String? multipartOverride;
    final mockHttp = MockClient((request) async {
      if (request.url.path.endsWith('/owner/pets/12') && request.method == 'POST') {
        multipartOverride = request.body.contains('_method') ? 'PUT' : null;
      }
      if (request.url.path.endsWith('/owner/pets/12') && request.method == 'DELETE') {
        return http.Response(jsonEncode({'success': true, 'message': 'Deleted'}), 200);
      }
      if (request.url.path.endsWith('/owner/pets/12/consents')) {
        return http.Response(jsonEncode({'success': true, 'message': 'Saved'}), 200);
      }
      return http.Response(
        jsonEncode({
          'success': true,
          'data': {
            'id': 12,
            'patient_code': 'PET-0012',
            'name': 'Mochi',
            'species_name': 'Kucing',
            'breed_name': 'Persia',
            'sex': 'Betina',
            'weight_kg': 3.5,
            'condition_status': 'Sehat',
          },
        }),
        200,
      );
    });

    api = VetApiClient(tokenStorage: storage, httpClient: mockHttp);
    final repo = PetRepository(apiClient: api);

    final updated = await repo.updatePet(
      12,
      name: 'Mochi',
      speciesName: 'Kucing',
      photoFile: MultipartUploadFile(
        field: 'photo',
        filename: 'mochi.jpg',
        bytes: Uint8List.fromList([1, 2, 3]),
      ),
    );

    expect(updated.name, 'Mochi');
    expect(updated.patientCode, 'PET-0012');
    expect(multipartOverride, 'PUT');

    await repo.updateClinicConsent(petId: 12, clinicId: 3, shareMedicalRecords: false);
    await repo.deletePet(12);
  });

  test('ClinicBookingRepository & BillingRepository enforce appointment & 202 pending payment flow', () async {
    final mockHttp = MockClient((request) async {
      if (request.url.path.endsWith('/clinics')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {
                'id': 3,
                'name': 'Klinik Hewan Harmoni',
                'address': 'Jl. Melati 10',
                'city': 'Bandung',
                'is_open_now': true,
                'has_vaccination': true,
              }
            ],
            'meta': {'current_page': 1, 'per_page': 20, 'total': 1, 'last_page': 1},
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/clinics/3/availability')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'clinic_id': 3,
              'date': '2026-12-20',
              'is_closed': false,
              'slots': [
                {'time': '09:00', 'is_available': true},
                {'time': '10:00', 'is_available': false},
              ],
            },
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/owner/appointments') && request.method == 'POST') {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 50,
              'booking_number': 'VTC-201226ABC',
              'clinic_id': 3,
              'pet_id': 12,
              'clinic_service_id': 4,
              'appointment_date': '2026-12-20',
              'appointment_time': '09:00:00',
              'status': 'pending',
              'complaint': 'Vaksin tahunan',
              'clinic': {'id': 3, 'name': 'Klinik Hewan Harmoni'},
              'pet': {'id': 12, 'name': 'Mochi'},
              'service': {'id': 4, 'name': 'Vaksinasi', 'price': 150000},
            },
          }),
          201,
        );
      }
      if (request.url.path.endsWith('/owner/queue/live')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'queue': {
                'id': 88,
                'queue_number': 'A-04',
                'queue_code': 'Q-088',
                'pet_owner_id': 21,
                'status': 'waiting_triage',
                'pet': {'name': 'Mochi'},
                'clinic': {'name': 'Klinik Hewan Harmoni'},
              },
              'active_queues': [],
              'currently_serving': {'queue_number': 'A-02'},
              'ahead_count': 2,
              'estimated_wait_minutes': 20,
            },
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/owner/invoices/90/pay')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 901,
              'payment_number': 'PAY-901',
              'payment_method_code': 'qris',
              'amount': 150000,
              'status': 'pending',
            },
          }),
          202,
        );
      }
      return http.Response(jsonEncode({'success': true, 'data': []}), 200);
    });

    api = VetApiClient(tokenStorage: storage, httpClient: mockHttp);
    final bookingRepo = ClinicBookingRepository(apiClient: api);
    final billingRepo = BillingRepository(apiClient: api);

    final clinicsPage = await bookingRepo.fetchClinics();
    expect(clinicsPage.items.single.name, 'Klinik Hewan Harmoni');

    final avail = await bookingRepo.fetchAvailability(clinicId: 3, date: '2026-12-20');
    expect(avail.slots.first.isAvailable, isTrue);

    final booking = await bookingRepo.createAppointment(
      clinicId: 3,
      petId: 12,
      clinicServiceId: 4,
      appointmentDate: '2026-12-20',
      appointmentTime: '09:00',
      complaint: 'Vaksin tahunan',
      consentMedicalAccess: true,
    );
    expect(booking.bookingCode, 'VTC-201226ABC');

    final live = await bookingRepo.fetchLiveQueue(myOwnerId: 21);
    expect(live!.aheadCount, 2);
    expect(live.currentlyServing, 'A-02');

    final payment = await billingRepo.submitOwnerPayment(
      invoiceId: 90,
      paymentMethodCode: 'qris',
      amount: 150000,
    );
    // Security invariant: owner submission stays pending awaiting cashier verification
    expect(payment.status, 'pending');
    expect(payment.statusLabel, 'Menunggu Verifikasi Kasir');
  });

  test('EngagementRepository & HealthRepository parse notifications, AI chat, vaccines, prescriptions', () async {
    final mockHttp = MockClient((request) async {
      if (request.url.path.endsWith('/notifications')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'unread_count': 1,
              'notifications': [
                {
                  'id': 5,
                  'title': 'Antrean Dipanggil',
                  'body': 'Giliran Mochi di ruang periksa.',
                  'type': 'queue',
                  'created_at': '2026-12-14T10:00:00Z',
                  'read_at': null,
                }
              ],
            },
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/owner/ai/chat')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 41,
              'title': 'Kucing Kurang Nafsu Makan',
              'pet_id': 12,
              'use_pet_profile': true,
              'use_medical_history': true,
              'updated_at': '2026-12-14T10:05:00Z',
              'messages': [
                {'id': 1, 'role': 'user', 'content': 'Mochi lemas', 'created_at': '2026-12-14T10:05:00Z'},
                {'id': 2, 'role': 'assistant', 'content': 'Pantau asupan cairan dan bawa ke dokter bila > 24 jam.', 'created_at': '2026-12-14T10:05:02Z'},
              ],
            },
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/owner/vaccinations')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {
                'id': 11,
                'vaccine_name': 'F3 Core',
                'administered_date': '2026-01-10',
                'next_due_date': '2027-01-10',
                'pet': {'name': 'Mochi'},
              }
            ],
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/owner/prescriptions')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {
                'id': 22,
                'prescription_number': 'RX-022',
                'status': 'waiting',
                'pet': {'name': 'Mochi'},
                'clinic': {'name': 'Harmoni'},
                'doctor': {'user': {'name': 'Drh. Adi'}},
                'items': [
                  {
                    'medicine_name': 'Vitamin B Complex',
                    'dosage_instruction': '1x sehari 1/2 tablet',
                    'quantity_prescribed': 5,
                    'quantity_dispensed': 0,
                  }
                ],
              }
            ],
          }),
          200,
        );
      }
      return http.Response(jsonEncode({'success': true, 'message': 'ok'}), 200);
    });

    api = VetApiClient(tokenStorage: storage, httpClient: mockHttp);
    final engagement = EngagementRepository(apiClient: api);
    final health = HealthRepository(apiClient: api);

    final notifPage = await engagement.fetchNotifications();
    expect(notifPage.unreadCount, 1);
    expect(notifPage.items.single.isUnread, isTrue);

    final conv = await engagement.sendAiChat(petId: 12, message: 'Mochi lemas');
    expect(conv.messages.length, 2);
    expect(conv.messages.last.isUser, isFalse);

    final vaccines = await health.fetchVaccinations();
    expect(vaccines.single.name, 'F3 Core');

    final rxPage = await health.fetchPrescriptions();
    expect(rxPage.items.single.statusLabel, 'Menunggu Apoteker');

    final registered = await engagement.syncDeviceToken(explicitToken: 'fcm-test-tok');
    expect(registered, isTrue);
    await engagement.unregisterDeviceToken();
    expect(engagement.registeredDeviceToken, isNull);
  });

  test('Phase 13 bug fixes: object PetTaxonomy, sibling AI messages, string currentlyServing & displayMessage', () async {
    final mockHttp = MockClient((request) async {
      if (request.url.path.endsWith('/taxonomy/pets')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'species': [
                {'id': 1, 'name': 'Kucing', 'slug': 'kucing'},
                {'id': 2, 'name': 'Anjing', 'slug': 'anjing'},
              ],
              'breeds': [
                {'id': 10, 'name': 'Persia', 'species_id': 1},
              ],
            },
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/owner/ai/chat')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'conversation': {
                'id': 77,
                'title': 'Demam ringan',
                'use_pet_profile': true,
                'use_medical_history': false,
                'updated_at': '2026-12-14T14:00:00Z',
              },
              'user_message': {'id': 1, 'sender': 'user', 'content': 'Halo dokter AI'},
              'assistant_message': {'id': 2, 'sender': 'assistant', 'content': 'Silakan cek suhu hewan.'},
            },
          }),
          200,
        );
      }
      if (request.url.path.endsWith('/owner/queue/live')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'queue': {
                'id': 5,
                'queue_number': 'A-01',
                'status': 'waiting',
                'pet': {'name': 'Kiki'},
                'clinic': {'name': 'Klinik Dago'},
                'service': {'name': 'Konsultasi Umum'},
                'appointment': {
                  'booking_number': 'VTC-291226KIK',
                  'qr_token': 'VTCQR-KIK001',
                },
              },
              'active_queues': [],
              'upcoming_bookings': [],
              'currently_serving': 'A-01',
              'ahead_count': 0,
              'estimated_wait_minutes': 5,
            },
          }),
          200,
        );
      }
      return http.Response(
        jsonEncode({
          'success': false,
          'message': 'Validasi data gagal. Periksa kembali input Anda.',
          'errors': {
            'species_name': ['The species name field must not be greater than 60 characters.'],
          },
        }),
        422,
      );
    });

    final client = VetApiClient(tokenStorage: storage, httpClient: mockHttp);
    final petRepo = PetRepository(apiClient: client);
    final engagement = EngagementRepository(apiClient: client);
    final bookingRepo = ClinicBookingRepository(apiClient: client);

    final tax = await petRepo.fetchTaxonomy();
    expect(tax.species, ['Kucing', 'Anjing']);
    expect(tax.breeds, ['Persia']);

    final conv = await engagement.sendAiChat(message: 'Halo dokter AI');
    expect(conv.messages.length, 2);
    expect(conv.messages.first.text, 'Halo dokter AI');
    expect(conv.messages.first.isUser, isTrue);
    expect(conv.messages.last.text, 'Silakan cek suhu hewan.');
    expect(conv.messages.last.isUser, isFalse);

    final queue = await bookingRepo.fetchLiveQueue();
    expect(queue!.currentlyServing, 'A-01');
    expect(queue.queue!.serviceName, 'Konsultasi Umum');
    expect(queue.queue!.qrToken, 'VTCQR-KIK001');

    try {
      await client.postJson('/owner/pets', body: {});
      fail('Expected 422');
    } on ApiException catch (e) {
      expect(e.displayMessage, 'The species name field must not be greater than 60 characters.');
    }
  });
}

