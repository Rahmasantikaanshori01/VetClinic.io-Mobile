import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/storage/token_storage.dart';
import 'package:mobile/main.dart';
import 'package:mobile/state/app_controller.dart';
import 'package:mobile/widgets/custom_header.dart';
import 'package:mobile/widgets/vet_logo.dart';

void main() {
  testWidgets('Splash boots to Welcome when unauthenticated and Login navigates to Home with real data', (tester) async {
    final storage = InMemoryTokenStorage();
    final mockHttp = MockClient((request) async {
      final path = request.url.path;
      if (path.endsWith('/auth/login')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'token': 'mobile-jwt-1',
              'user': {
                'id': 5,
                'name': 'Dina Putri',
                'initials': 'DP',
                'email': 'dina@email.com',
                'phone': '08123',
                'address': 'Jakarta',
                'status': 'active',
                'two_factor_enabled': false,
                'preferences': {'theme': 'light'},
                'global_roles': ['pet-owner'],
                'pet_owner_id': 15,
              },
            },
          }),
          200,
        );
      }
      if (path.endsWith('/owner/pets')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {
                'id': 10,
                'patient_code': 'PET-10',
                'name': 'Nori',
                'species_name': 'Kucing',
                'breed_name': 'Domestik',
                'sex': 'Betina',
                'weight_kg': 4.1,
                'condition_status': 'Sehat',
              }
            ],
          }),
          200,
        );
      }
      if (path.endsWith('/notifications')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {'unread_count': 2, 'notifications': []},
          }),
          200,
        );
      }
      if (path.endsWith('/owner/queue/live')) {
        return http.Response(jsonEncode({'success': true, 'data': null}), 200);
      }
      return http.Response(
        jsonEncode({
          'success': true,
          'data': [],
          'meta': {'current_page': 1, 'per_page': 20, 'total': 0, 'last_page': 1},
        }),
        200,
      );
    });

    final api = VetApiClient(tokenStorage: storage, httpClient: mockHttp);
    final controller = AppController(tokenStorage: storage, apiClient: api);
    addTearDown(controller.dispose);

    await tester.pumpWidget(VetClinicApp(controller: controller));
    // Wait for Splash 900ms + 200ms boot sequence
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.text('Masuk ke Akun'), findsOneWidget);

    await tester.ensureVisible(find.text('Masuk ke Akun'));
    await tester.tap(find.text('Masuk ke Akun'));
    await tester.pumpAndSettle();

    expect(find.text('Selamat datang kembali'), findsOneWidget);
    expect(find.textContaining('Google'), findsNothing);

    // Fill email & password fields and submit
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'dina@email.com');
    await tester.enterText(fields.at(1), 'secret1234');
    await tester.ensureVisible(find.text('Masuk'));
    await tester.tap(find.text('Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Halo, Dina 👋'), findsOneWidget);
    expect(find.text('Bagaimana kabar anabulmu?'), findsOneWidget);
    expect(find.byType(UserAvatar), findsOneWidget);
    expect(find.byIcon(Icons.notifications_none_rounded), findsOneWidget);
    expect(find.byType(VetLogo), findsNothing);
    expect(find.text('Nori'), findsOneWidget);
    expect(await storage.readToken(), 'mobile-jwt-1');
  });

  testWidgets('Authenticated session restores directly to Home and opens Payments with pending flow', (tester) async {
    final storage = InMemoryTokenStorage('valid-token');
    final mockHttp = MockClient((request) async {
      final path = request.url.path;
      if (path.endsWith('/auth/me')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 5,
              'name': 'Rani Sari',
              'initials': 'RS',
              'email': 'rani@email.com',
              'phone': '0812',
              'address': '',
              'status': 'active',
              'two_factor_enabled': false,
              'preferences': {'theme': 'light'},
              'global_roles': ['pet-owner'],
              'pet_owner_id': 16,
            },
          }),
          200,
        );
      }
      if (path.endsWith('/owner/invoices')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {
                'id': 77,
                'invoice_number': 'INV-077',
                'clinic': {'name': 'Klinik Harmoni'},
                'pet': {'name': 'Kiko'},
                'total_amount': 125000,
                'paid_amount': 0,
                'remaining_amount': 125000,
                'status': 'issued',
                'payment_status': 'unpaid',
                'issued_at': '2026-12-14',
              }
            ],
            'meta': {'current_page': 1, 'per_page': 20, 'total': 1, 'last_page': 1},
          }),
          200,
        );
      }
      if (path.endsWith('/owner/invoices/77')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 77,
              'invoice_number': 'INV-077',
              'clinic': {'name': 'Klinik Harmoni'},
              'pet': {'name': 'Kiko'},
              'total_amount': 125000,
              'paid_amount': 0,
              'remaining_amount': 125000,
              'status': 'issued',
              'payment_status': 'unpaid',
              'issued_at': '2026-12-14',
              'items': [
                {'description': 'Konsultasi Dokter', 'quantity': 1, 'unit_price': 125000, 'total_price': 125000}
              ],
              'payments': [],
            },
          }),
          200,
        );
      }
      if (path.endsWith('/payment-methods')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {'id': 1, 'code': 'qris', 'name': 'QRIS', 'is_active': true},
              {'id': 2, 'code': 'tunai', 'name': 'Tunai', 'is_active': true},
            ],
          }),
          200,
        );
      }
      if (path.endsWith('/owner/invoices/77/pay')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 333,
              'payment_number': 'PAY-333',
              'payment_method_code': 'qris',
              'amount': 125000,
              'status': 'pending',
            },
          }),
          202,
        );
      }
      if (path.endsWith('/owner/queue/live')) {
        return http.Response(jsonEncode({'success': true, 'data': null}), 200);
      }
      return http.Response(
        jsonEncode({'success': true, 'data': []}),
        200,
      );
    });

    final api = VetApiClient(tokenStorage: storage, httpClient: mockHttp);
    final controller = AppController(tokenStorage: storage, apiClient: api);
    addTearDown(controller.dispose);

    await tester.pumpWidget(VetClinicApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.text('Halo, Rani 👋'), findsOneWidget);

    await tester.ensureVisible(find.textContaining('Tagihan'));
    await tester.tap(find.textContaining('Tagihan'));
    await tester.pumpAndSettle();

    expect(find.text('INV-077'), findsOneWidget);
    await tester.ensureVisible(find.text('INV-077'));
    await tester.tap(find.text('INV-077'));
    await tester.pumpAndSettle();

    expect(find.text('Konsultasi Dokter x1'), findsOneWidget);
    await tester.ensureVisible(find.text('Ajukan Konfirmasi Pembayaran'));
    await tester.tap(find.text('Ajukan Konfirmasi Pembayaran'));
    await tester.pumpAndSettle();

    expect(find.text('Menunggu Verifikasi Kasir'), findsOneWidget);
  });

  testWidgets('Pet Owner registration and 360px viewport render cleanly without Google sign-in or overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final storage = InMemoryTokenStorage();
    final mockHttp = MockClient((request) async {
      final path = request.url.path;
      if (path.endsWith('/auth/register')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'token': 'mobile-reg-jwt',
              'pending_walkin_claim': false,
              'user': {
                'id': 99,
                'name': 'Bima Pratama',
                'initials': 'BP',
                'email': 'bima.reg@email.com',
                'phone': '0812999888',
                'status': 'active',
                'two_factor_enabled': false,
                'preferences': {'theme': 'light'},
                'global_roles': ['pet-owner'],
                'pet_owner_id': 99,
              },
            },
          }),
          201,
        );
      }
      if (path.endsWith('/owner/visits')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {
                'id': 501,
                'visit_number': 'VST-20261228-ABCD',
                'visit_date': '2026-12-28T10:00:00Z',
                'status': 'completed',
                'clinic': {'name': 'Klinik Harmoni Nusantara'},
                'pet': {'name': 'Oyen'},
                'queue': {'queue_number': 'B-01'},
                'medical_record': {'primary_diagnosis': 'Sehat'},
                'invoice': {'invoice_number': 'INV-501', 'status': 'paid'},
              }
            ],
            'meta': {'current_page': 1, 'per_page': 20, 'total': 1, 'last_page': 1},
          }),
          200,
        );
      }
      return http.Response(jsonEncode({'success': true, 'data': []}), 200);
    });

    final api = VetApiClient(tokenStorage: storage, httpClient: mockHttp);
    final controller = AppController(tokenStorage: storage, apiClient: api);
    addTearDown(controller.dispose);

    await tester.pumpWidget(VetClinicApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Mulai Sekarang'));
    await tester.tap(find.text('Mulai Sekarang'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Bima Pratama');
    await tester.enterText(fields.at(1), 'bima.reg@email.com');
    await tester.enterText(fields.at(2), '0812999888');
    await tester.enterText(fields.at(3), 'Jl. Anggrek 10');
    await tester.enterText(fields.at(4), 'Password123!');
    await tester.enterText(fields.at(5), 'Password123!');
    await tester.ensureVisible(find.text('Daftar Sekarang'));
    await tester.tap(find.text('Daftar Sekarang'));
    await tester.pumpAndSettle();

    expect(find.text('Halo, Bima 👋'), findsOneWidget);
    expect(controller.visitHistory.length, 1);
    expect(await storage.readToken(), 'mobile-reg-jwt');

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Email Belum Terverifikasi'), findsOneWidget);
    expect(find.text('Verifikasi Email Belum Selesai'), findsOneWidget);
  });

  testWidgets('Tanya AI renders user chat bubble on right and assistant bubble on left without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final storage = InMemoryTokenStorage('valid-token');
    final mockHttp = MockClient((request) async {
      final path = request.url.path;
      if (path.endsWith('/auth/me')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 5,
              'name': 'Dina Putri',
              'initials': 'DP',
              'email': 'dina@email.com',
              'phone': '0812',
              'address': '',
              'status': 'active',
              'two_factor_enabled': false,
              'preferences': {'theme': 'light'},
              'global_roles': ['pet-owner'],
              'pet_owner_id': 15,
            },
          }),
          200,
        );
      }
      if (path.endsWith('/owner/ai/chat')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'conversation': {
                'id': 12,
                'title': 'Perawatan Kucing',
                'use_pet_profile': true,
                'use_medical_history': false,
                'updated_at': '2026-12-29T10:00:00Z',
              },
              'user_message': {
                'id': 101,
                'sender': 'user',
                'content': 'Bagaimana cara merawat bulu kucing Persia agar tidak mudah kusut setiap hari?',
                'created_at': '2026-12-29T10:00:00Z',
              },
              'assistant_message': {
                'id': 102,
                'sender': 'assistant',
                'content': 'Sisir bulu kucing Persia secara lembut setiap hari menggunakan sisir khusus hewan, jaga kebersihan area mata dan telinga, serta berikan pakan bernutrisi seimbang.',
                'created_at': '2026-12-29T10:00:01Z',
              },
            },
          }),
          200,
        );
      }
      return http.Response(jsonEncode({'success': true, 'data': []}), 200);
    });

    final api = VetApiClient(tokenStorage: storage, httpClient: mockHttp);
    final controller = AppController(tokenStorage: storage, apiClient: api);
    addTearDown(controller.dispose);

    await tester.pumpWidget(VetClinicApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tanya AI'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField),
      'Bagaimana cara merawat bulu kucing Persia agar tidak mudah kusut setiap hari?',
    );
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    final userBubble = find.ancestor(
      of: find.textContaining('Bagaimana cara merawat bulu kucing Persia'),
      matching: find.byType(Align),
    ).first;
    final aiBubble = find.ancestor(
      of: find.textContaining('Sisir bulu kucing Persia secara lembut'),
      matching: find.byType(Align),
    ).first;

    expect(tester.widget<Align>(userBubble).alignment, Alignment.centerRight);
    expect(tester.widget<Align>(aiBubble).alignment, Alignment.centerLeft);
  });

  testWidgets('Dynamic Clinics directory loads from API and blocks booking when clinic becomes inactive', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    bool klinikDinonaktifkan = false;
    final storage = InMemoryTokenStorage('valid-token');
    final mockHttp = MockClient((request) async {
      final path = request.url.path;
      if (path.endsWith('/auth/me')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 5,
              'name': 'Dina Putri',
              'initials': 'DP',
              'email': 'dina@email.com',
              'phone': '0812',
              'address': '',
              'status': 'active',
              'two_factor_enabled': false,
              'preferences': {'theme': 'light'},
              'global_roles': ['pet-owner'],
              'pet_owner_id': 15,
            },
          }),
          200,
        );
      }
      if (path.endsWith('/clinics')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': klinikDinonaktifkan
                ? []
                : [
                    {
                      'id': 41,
                      'registration_number': 'REG-KL-41',
                      'name': 'Klinik Mitra Aktif',
                      'city': 'Bandung',
                      'address': 'Jl. Dago No. 12',
                      'status': 'active',
                      'is_open_now': true,
                      'operating_status_label': 'Buka Sekarang',
                      'doctors_count': 2,
                      'services': [
                        {'id': 1, 'name': 'Vaksinasi', 'category': 'Preventif', 'price': 150000, 'duration_minutes': 30, 'is_active': true},
                      ],
                    }
                  ],
            'meta': {'current_page': 1, 'per_page': 20, 'total': klinikDinonaktifkan ? 0 : 1, 'last_page': 1},
          }),
          200,
        );
      }
      if (path.endsWith('/clinics/41')) {
        if (klinikDinonaktifkan) {
          return http.Response(
            jsonEncode({'success': false, 'message': 'Klinik tidak ditemukan atau belum aktif.'}),
            404,
          );
        }
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 41,
              'name': 'Klinik Mitra Aktif',
              'city': 'Bandung',
              'address': 'Jl. Dago No. 12',
              'status': 'active',
              'is_open_now': true,
              'operating_status_label': 'Buka Sekarang',
              'services': [
                {'id': 1, 'name': 'Vaksinasi', 'category': 'Preventif', 'price': 150000, 'duration_minutes': 30, 'is_active': true},
              ],
            },
          }),
          200,
        );
      }
      return http.Response(jsonEncode({'success': true, 'data': []}), 200);
    });

    final api = VetApiClient(tokenStorage: storage, httpClient: mockHttp);
    final controller = AppController(tokenStorage: storage, apiClient: api);
    addTearDown(controller.dispose);

    await tester.pumpWidget(VetClinicApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Klinik'));
    await tester.pumpAndSettle();

    expect(find.text('Klinik Mitra Aktif'), findsOneWidget);
    expect(find.text('Bandung'), findsOneWidget);
    expect(find.text('Buka Sekarang'), findsAtLeastNWidgets(2));

    // Deactivate clinic before opening booking detail -> prevents booking and clears stale list
    klinikDinonaktifkan = true;
    await tester.tap(find.text('Klinik Mitra Aktif'));
    await tester.pumpAndSettle();

    expect(find.text('Klinik Tidak Tersedia'), findsOneWidget);
  });

  testWidgets('Queue screen displays active confirmed booking and QR check-in token before clinic check-in',
      (tester) async {
    final storage = InMemoryTokenStorage('owner-queue-booking-token');

    final mockHttp = MockClient((request) async {
      final path = request.url.path;
      if (path.endsWith('/auth/me')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'id': 31,
              'name': 'Dina Ardiana',
              'initials': 'DA',
              'email': 'dina@example.com',
              'phone': '08123456789',
              'status': 'active',
              'global_roles': ['pet-owner'],
              'pet_owner_id': 88,
            },
          }),
          200,
        );
      }
      if (path.endsWith('/owner/appointments')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              {
                'id': 501,
                'booking_number': 'VTC-291226ABC',
                'qr_token': 'VTCQR-ABC123DEF456',
                'clinic_id': 40,
                'appointment_date': '2026-12-29',
                'appointment_time': '10:00:00',
                'status': 'confirmed',
                'complaint': 'Pemeriksaan rutin',
                'clinic': {'id': 40, 'name': 'Klinikku'},
                'pet': {'id': 1, 'name': 'Milo'},
                'pet_owner': {'id': 88, 'full_name': 'Dina Ardiana'},
                'service': {'id': 2, 'name': 'Konsultasi Umum', 'price': 100000},
                'doctor': {
                  'id': 5,
                  'user': {'name': 'Drh. Gita'},
                },
                'queue': null,
              }
            ],
            'meta': {'current_page': 1, 'per_page': 20, 'total': 1, 'last_page': 1},
          }),
          200,
        );
      }
      if (path.endsWith('/owner/queue/live')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'queue': null,
              'active_queues': [],
              'upcoming_bookings': [
                {
                  'id': 501,
                  'booking_number': 'VTC-291226ABC',
                  'qr_token': 'VTCQR-ABC123DEF456',
                  'clinic_id': 40,
                  'appointment_date': '2026-12-29',
                  'appointment_time': '10:00:00',
                  'status': 'confirmed',
                  'complaint': 'Pemeriksaan rutin',
                  'clinic': {'id': 40, 'name': 'Klinikku'},
                  'pet': {'id': 1, 'name': 'Milo'},
                  'pet_owner': {'id': 88, 'full_name': 'Dina Ardiana'},
                  'service': {'id': 2, 'name': 'Konsultasi Umum', 'price': 100000},
                  'doctor': {
                    'id': 5,
                    'user': {'name': 'Drh. Gita'},
                  },
                  'queue': null,
                }
              ],
              'currently_serving': null,
              'ahead_count': 0,
              'estimated_wait_minutes': 0,
            },
          }),
          200,
        );
      }
      return http.Response(jsonEncode({'success': true, 'data': []}), 200);
    });

    final api = VetApiClient(tokenStorage: storage, httpClient: mockHttp);
    final controller = AppController(tokenStorage: storage, apiClient: api);
    addTearDown(controller.dispose);

    await tester.pumpWidget(VetClinicApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();

    expect(find.textContaining('Antrean & QR'), findsOneWidget);
    await tester.tap(find.textContaining('Antrean & QR'));
    await tester.pumpAndSettle();

    expect(find.text('VTC-291226ABC'), findsOneWidget);
    expect(find.text('Klinikku • Milo'), findsOneWidget);
    expect(find.text('QR Check-In Booking'), findsOneWidget);
    expect(find.text('Belum ada booking atau antrean aktif saat ini'), findsNothing);
  });
}

