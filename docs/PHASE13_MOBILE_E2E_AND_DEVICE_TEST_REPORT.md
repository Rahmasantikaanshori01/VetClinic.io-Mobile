# VetClinic.io — Phase 13: Mobile End-to-End Integration, Real API Validation & Android Device Test Report

**Tanggal Pengujian:** 2026-12-14  
**Workspace Mobile:** `E:\Traspac\VetClinic.io\mobile`  
**Workspace Backend:** `E:\Traspac\VetClinic.io\website\backend`  
**Database:** MySQL `vetclinic_db`  
**Reviewer:** Principal Software Architect / Senior Flutter QA Engineer / Security & DB Auditor

---

## 1. Environment

| Komponen | Hasil Pemeriksaan |
|---|---|
| Flutter SDK | `3.50.2` (channel `stable`) |
| Dart SDK | `3.14.2` |
| Java / JDK | OpenJDK `17.0.18` (Temurin) |
| Android Gradle / AGP / Kotlin | Gradle Wrapper `9.5.0`, AGP `9.3.1`, Kotlin `2.4.20` |
| ADB | `C:\platform-tools\adb.exe` (daemon aktif; `List of devices attached` kosong) |
| Android Emulator | Tidak ada AVD terdaftar (`emulator -list-avds` kosong) |
| PHP & Composer | PHP `8.2.12`, Composer `2.8.11` |
| MySQL CLI | `C:\xampp\mysql\bin\mysql.exe` (server aktif di `127.0.0.1:3306`) |
| Backend `vendor/autoload.php` | **Tersedia** (`vendor/` dan `composer.lock` lengkap) |
| Konfigurasi Backend Non-Secret | `APP_ENV=local`, `APP_TIMEZONE=Asia/Jakarta`, `SANCTUM_EXPIRATION=1440`, `DB_CONNECTION=mysql`, `DB_DATABASE=vetclinic_db`, `FILESYSTEM_DISK=local` |
| Konfigurasi API Mobile | `API_BASE_URL` default `http://10.0.2.2:8000/api/v1`; `--dart-define=ENABLE_FCM=false` |

---

## 2. Backend Connectivity

- Laravel server dijalankan lokal (`php artisan serve --host=127.0.0.1 --port=8000`) terhubung langsung ke MySQL `vetclinic_db`.
- Probe awal `GET http://127.0.0.1:8000/api/v1/payment-methods` mengembalikan HTTP `200`.
- `php artisan route:list --path=api/v1 --json` mengonfirmasi **145 API routes** aktif.
- `config/cors.php` mengizinkan `api/*`, header `Authorization`, `Content-Type`, `Accept`, `X-Clinic-ID` untuk client web/lokal; client native Flutter terhubung langsung ke `/api/v1`.

---

## 3. API Endpoint Matrix (Teruji ke Laravel + MySQL Aktif)

| Fitur | Endpoint Aktual | Method | Hasil Uji Nyata |
|---|---|---|---|
| Public Health / PM | `/api/v1/payment-methods` | `GET` | `200` (4 metode aktif) |
| Taxonomy Master | `/api/v1/taxonomy/pets` | `GET` | `200` (memicu perbaikan bug object mapping di Mobile) |
| Clinics Discovery | `/api/v1/clinics`, `/api/v1/clinics/{id}`, `/api/v1/clinics/{id}/availability` | `GET` | `200`; klinik `pending` terfilter keluar |
| Auth Register & Login | `/api/v1/auth/register`, `/api/v1/auth/login` | `POST` | `201`/`200` untuk `pet-owner`; akun staf ditolak |
| Auth Profile & Password | `/api/v1/auth/me`, `/api/v1/auth/profile`, `/api/v1/auth/password`, `/api/v1/auth/logout` | `GET`/`PUT`/`POST` | `200`; avatar PNG multipart tersimpan; token tercabut saat logout |
| Pet Management | `/api/v1/owner/pets`, `/api/v1/owner/pets/{id}`, `/api/v1/owner/pets/{id}/consents` | `GET`/`POST`/`PUT`/`DELETE` | `201`/`200`; foto multipart + `_method=PUT` berhasil; persistensi terverifikasi |
| Appointments | `/api/v1/owner/appointments`, `/{id}/reschedule`, `/{id}/cancel` | `GET`/`POST` | `201`/`200`; double-booking ditolak `409`/`422` |
| Queue Live | `/api/v1/owner/queue/live` | `GET` | `200`; mengembalikan `queue`, `currently_serving`, `ahead_count` |
| Medical Records & Attachment | `/api/v1/owner/medical-records/{id}`, `/medical-attachments/{id}/download`, `/vaccinations`, `/follow-ups` | `GET` | `200`; download PNG Bearer valid (`[137, 80, 78, 71]`); tanpa `internal_notes` |
| Prescriptions | `/api/v1/owner/prescriptions`, `/api/v1/owner/prescriptions/{id}` | `GET` | `200` (read-only pada data demo) |
| Billing & Payment | `/api/v1/owner/invoices`, `/{id}`, `POST /api/v1/owner/invoices/{id}/pay` | `GET`/`POST` | `200`/`202` (`pending` hingga kasir konfirmasi -> `paid`) |
| Notifications & Push Token | `/api/v1/notifications`, `POST/DELETE /api/v1/notifications/device-tokens` | `GET`/`POST`/`DELETE` | `200`/`201` terverifikasi |
| Tanya AI | `/api/v1/owner/ai/chat`, `PATCH /conversations/{id}/consent`, `DELETE /conversations/{id}` | `POST`/`PATCH`/`DELETE` | `200` (memicu perbaikan sinkronisasi pesan di Mobile) |

---

## 4. Authentication Results (Real API)

- Registrasi dua akun isolasi (`e2e_owner_a_*@example.test`, `e2e_owner_b_*@example.test`) berhasil (`201`).
- Token Sanctum tersimpan via `TokenStorage` (`SecureTokenStorage` memakai `FlutterSecureStorage` di perangkat nyata; `InMemoryTokenStorage` pada harness test).
- Login dengan akun staf (`superadmin@vetclinic.io` pada `expected_role: 'pet-owner'`) dan kredensial salah ditolak backend (`403`/`401`/`422`).
- Update profil + upload avatar PNG `multipart` dan ubah kata sandi (`PUT /auth/password`) berhasil, diikuti re-login kata sandi baru.
- Simulasi restart aplikasi memanggil `AppController.restoreSession()` -> berhasil memulihkan `currentUser` via `GET /auth/me`.
- Setelah `logout()`, token dihapus dan pemakaian ulang token lama pada `restoreSession()` ditolak (`401`) serta mengembalikan `false`.

---

## 5. Pet Management Results (Real API)

- Mengambil master taksonomi (`GET /taxonomy/pets`), membuat hewan (`POST /owner/pets` dengan file foto PNG multipart), memperbarui hewan (`POST /owner/pets/{id}` dengan `_method=PUT` dan foto baru), serta verifikasi ulang via `GET /owner/pets/{id}` memastikan perubahan persisten di MySQL.
- Persetujuan rekam medis klinik (`POST /owner/pets/{id}/consents`) tersimpan sukses.
- Menghapus hewan milik sendiri (`DELETE /owner/pets/{id}`) berhasil.
- Akses lintas akun terhadap data hewan diblokir (`403`/`404`).

---

## 6. Clinic Discovery Results (Real API)

- `GET /clinics` hanya mengembalikan klinik operasional aktif (`Klinik Satwa Sejahtera` & `Klinik Hewan PawCare`); klinik berstatus `pending` (`Klinik Hewan Sahabat Satwa`) tidak muncul.
- `GET /clinics/1` memuat daftar layanan, jam operasional 7 hari, dan jadwal dokter sesuai database.

---

## 7. Appointment Workflow Results (Real API)

- `GET /clinics/1/availability` mengembalikan daftar slot riil klinik untuk tanggal terpilih dan dokter terkait.
- `POST /owner/appointments` membuat booking aktif dengan kode `booking_number` server.
- Pengajuan kedua pada slot/dokter/tanggal yang sama ditolak backend (`409`/`422`) untuk mencegah double-booking.
- `POST /owner/appointments/{id}/reschedule` dan `POST /owner/appointments/{id}/cancel` memperbarui jadwal dan status di database secara persisten.

---

## 8. Queue Results (Real API Cross-Role)

- Walk-in check-in oleh staf resepsionis (`POST /clinic/queues/walk-in`) membuat entri `Queue` dan `PatientVisit` di MySQL.
- `AppController.refreshLiveQueue()` (`GET /owner/queue/live`) mengembalikan objek `LiveQueueState` non-null lengkap dengan nomor antrean, nama layanan, status, `ahead_count`, `estimated_wait_minutes`, dan `currently_serving`.
- Widget polling 15 detik pada `QueueScreen` memanggil `startQueuePolling()` saat mount dan `stopQueuePolling()` saat unmount.

---

## 9. Medical Records Results (Real API Cross-Role)

- Alur penuh Paramedis (`POST /clinic/triage/visits/{visit}` dengan `nursing_notes` & vital signs) -> Dokter `in_service` -> Draft RME (`finalize: false`) -> Upload lampiran PNG privat -> Finalisasi RME (`finalize: true` dengan vaksinasi, follow-up, dan `internal_notes`).
- Mobile Pet Owner berhasil membaca RME final, vaksin (`E2E Core F3`), dan kontrol ulang (`Kontrol E2E 7 Hari`).
- Raw JSON response `GET /owner/medical-records/{id}` diverifikasi **tidak mengandung** field maupun nilai `internal_notes`.
- Unduhan lampiran via `GET /medical-attachments/{id}/download` dengan header `Authorization: Bearer` mengembalikan byte PNG valid (`[137, 80, 78, 71]`).

---

## 10. Prescription Results (Real API)

- Pengujian read-only akun demo terverifikasi membaca `GET /owner/prescriptions` (`200`) beserta item obat dan status dari Laravel (`Prescription::statusLabel`), tanpa memodifikasi data resep atau stok farmasi.

---

## 11. Billing Results (Real API Cross-Role)

- Kasir menerbitkan invoice untuk kunjungan E2E (`POST /clinic/billing/invoices` -> `201`).
- Mobile Pet Owner melihat tagihan belum lunas (`canPay == true`) dan mengirimkan pembayaran QRIS (`POST /owner/invoices/{id}/pay`) -> respons `202` berstatus **`pending`**, dan `selectedInvoice.isSettled` tetap `false`.
- Kasir mengonfirmasi pembayaran (`POST /clinic/billing/payments/{id}/confirm` -> `200`) -> Mobile me-refresh detail invoice dan memverifikasi `isSettled == true` (`Lunas`).

---

## 12. Notification & FCM Results

- Endpoint `GET /notifications`, `POST /notifications/device-tokens`, dan `DELETE /notifications/device-tokens` teruji berhasil pada backend Laravel + MySQL.
- `google-services.json` maupun dependensi SDK Firebase Cloud Messaging **belum dibundel** pada `mobile/android/app/`.
- Aplikasi beroperasi jujur tanpa memalsukan status FCM (`AppConstants.enableFcmPush == false` menampilkan status belum terkonfigurasi dan menggunakan endpoint API notifikasi internal). Push notification background/foreground native FCM berstatus **NOT VERIFIED** menunggu kredensial `google-services.json`.

---

## 13. Physical Device Test (`Vivo Y28 / Android 14 / API 34`)

- Pemeriksaan `C:\platform-tools\adb.exe devices -l` menunjukkan **0 perangkat terhubung** dan `emulator -list-avds` kosong.
- Pengujian instalasi dan interaksi UI langsung di perangkat fisik `Vivo Y28` maupun emulator Android berstatus **NOT VERIFIED (Blocked oleh ketersediaan perangkat fisik/emulator saat eksekusi)**.
- Seluruh pengujian E2E nyata pada fase ini dibuktikan pada layer HTTP nyata (`127.0.0.1:8000` + MySQL) serta widget test terisolasi (`flutter test`).

---

## 14. Security & Data Isolation Results (Real API)

Seluruh skenario negatif berikut diverifikasi menolak akses di sisi server:
1. Akses `/owner/pets` tanpa token -> `401 Unauthorized`.
2. Owner B mengakses `GET /owner/pets/{petA}`, `DELETE /owner/pets/{petA}` -> `403`/`404`.
3. Owner B mengakses `GET /owner/appointments/{apptA}`, `POST /owner/appointments/{apptA}/cancel` -> `403`/`404`.
4. Owner B mengakses data demo (`demoPet`, `demoRecord`, `demoInvoice`) -> `403`/`404`.
5. Owner B mengunduh lampiran medis Owner A (`/medical-attachments/{attA}/download`) -> `403`/`404`.
6. Owner B mengakses `/platform/dashboard` (`403`) dan `/clinic/appointments` (`400`/`403`).
7. Pemakaian ulang token setelah `/auth/logout` -> `401`.
8. Tidak ada token, password, atau kredensial statis dicetak pada log maupun source code aplikasi.

---

## 15. Database Integrity

- Seluruh **16 migrasi** Laravel pada `vetclinic_db` berstatus `Ran`.
- Data testing terisolasi (`e2e_owner_*`) beserta seluruh anak tabelnya (`medical_attachments` + file lokal, `medical_procedures`, `medical_records`, `vaccinations`, `follow_ups`, `triage_assessments`, `payments`, `invoice_items`, `invoices`, `queues`, `patient_visits`, `appointments`, `ai_conversations`, `device_tokens`, `pets`, `pet_owners`, `users`) dibersihkan tuntas setelah pengujian.
- Verifikasi akhir MySQL mengonfirmasi jumlah baris kembali tepat ke kondisi awal (`clinics=3`, `users=9`, `owners=1`, `pets=2`, `appointments=1`, `visits=1`, `queues=1`, `records=1`, `prescriptions=1`, `invoices=2`, `payment_methods=4`).

---

## 16. Regression Results (Setelah Perbaikan Bug Terakhir)

| Suite | Perintah Aktual | Hasil Aktual |
|---|---|---|
| Laravel Backend PHPUnit | `php artisan test` | **36 passed (365 assertions)** |
| Laravel Pint | `php vendor\bin\pint --test` | **Passed** |
| Laravel API Routes | `php artisan route:list --path=api/v1 --json` | **145 routes** |
| Flutter Static Analysis | `flutter analyze --no-fatal-infos --no-fatal-warnings` | **0 errors, 0 warnings** (41 info SDK/lint) |
| Flutter Automated Suite | `flutter test -r expanded` | **13/13 passed** (`api_client_and_security_test.dart`, `repositories_integration_test.dart`, `widget_flow_test.dart`) |
| Live HTTP E2E Run | `flutter test test/_live_e2e_verify_test.dart ...` (vs `127.0.0.1:8000`) | **Passed** (seluruh alur auth -> pet -> booking -> 5-role clinic -> billing -> IDOR) |

---

## 17. Android Build Results

- `flutter build apk --debug`: **Succeeded** (`build\app\outputs\flutter-apk\app-debug.apk`, waktu build `56.5s`).
- `flutter build apk --release`: belum dijalankan karena konfigurasi release signing keystore produksi (`signingConfigs.release`) masih menggunakan placeholder debug bawaan template.

---

## 18. Bugs Found (Selama Pengujian API Nyata Phase 13)

1. **`PetTaxonomy.fromJson` gagal pada payload objek Laravel `/taxonomy/pets`**: Backend mengembalikan array objek `{id, name, slug, breeds}`, sedangkan parser awal memanggil `.toString()` yang menghasilkan string Map > 60 karakter sehingga `POST /owner/pets` gagal `422: The species name field must not be greater than 60 characters`.
2. **`ApiException.displayMessage` menyembunyikan pesan error field spesifik dari Laravel**: Laravel `ApiResponse::error` mengirim `message: 'Validasi data gagal. Periksa kembali input Anda.'`, sementara cek awal hanya menampilkan `fieldErrors` jika `message == 'Validation failed'`.
3. **`EngagementRepository.sendAiChat` & `AppController.updateAiConsent` kehilangan daftar pesan aktif**: Endpoint `POST /owner/ai/chat` mengembalikan pesan baru pada key sibling `user_message` & `assistant_message` (bukan di dalam `conversation.messages`), dan `PATCH /consent` mengembalikan `conversation` tanpa `messages`.
4. **`QueueItem.fromJson` & `LiveQueueState.fromJson` tidak cocok dengan payload `QueueController::ownerLiveQueue`**: Backend mengirim `currently_serving` sebagai `String` (bukan `Map`) dan `service` langsung di root objek `queue` (bukan di `appointment.service`), serta tidak selalu mengirim `qr_token`.

---

## 19. Bugs Fixed

1. **`lib/models/models.dart`**: Memperbarui `PetTaxonomy.fromJson` untuk mengekstrak field `'name'` dari objek map (tetap kompatibel dengan list string), menambahkan `AiConversationModel.copyWith`, memperbaiki `LiveQueueState.fromJson` agar menerima `currently_serving` bertipe `String` maupun `Map`, serta memperbarui `QueueItem.fromJson` membaca `json['service'] ?? appointment['service']`, `assigned_doctor`, dan fallback `qrToken`.
2. **`lib/core/network/api_client.dart`**: Memperbarui `ApiException.displayMessage` agar memprioritaskan `fieldErrors.values.first.first` bila `fieldErrors` tidak kosong.
3. **`lib/repositories/engagement_repository.dart` & `lib/state/app_controller.dart`**: Menggabungkan `user_message` & `assistant_message` pada `sendAiChat`, mempertahankan riwayat pesan percakapan berjalan, serta menjaga list `messages` saat `updateAiConsent` memperbarui metadata persetujuan.
4. **`test/repositories_integration_test.dart`**: Menambahkan regression test khusus keempat perbaikan di atas dan memastikan `13/13` test lulus.

---

## 20. Remaining Limitations

1. **Perangkat Fisik (`Vivo Y28`) & Emulator Android tidak terpasang**: Runtime APK di Android 14 fisik/emulator belum dapat diverifikasi langsung pada sesi ini.
2. **Firebase Cloud Messaging (`google-services.json`) belum terpasang**: Push notifikasi native background/foreground belum aktif (aplikasi memakai notifikasi API + bridge aman `PushTokenProvider`).
3. **Google Sign-In & Payment Gateway Eksternal**: OAuth Google serta integrasi payment gateway real-time (webhook QRIS/VA otomatis) belum tersedia di backend; pembayaran QRIS/Transfer mengikuti alur `202 pending` terverifikasi kasir.
4. **Release Signing Keystore**: `app/build.gradle.kts` masih memakai signing debug untuk build release.

---

## 21. Production Risks

1. **Risiko Runtime UI/Hardware pada Perangkat Fisik (High jika belum diuji di Vivo Y28)**: Izin galeri `image_picker`, penanganan back button/lifecycle pada Android 14, serta akses LAN ke host API produksi/staging harus diverifikasi pada perangkat fisik `Vivo Y28` sebelum distribusi APK.
2. **Cleartext HTTP (`http://`)**: Sudah dibatasi hanya di `android/app/src/debug/AndroidManifest.xml`, namun build rilis produksi wajib mengarahkan `--dart-define=API_BASE_URL=https://...` ke endpoint HTTPS valid.
3. **Ketidakhadiran FCM**: Pet Owner tidak menerima notifikasi push saat aplikasi tertutup hingga `google-services.json` dan plugin FCM ditambahkan dengan `--dart-define=ENABLE_FCM=true`.

---

## 22. Verdict

**Status Phase 13: READY WITH DOCUMENTED LIMITATIONS (API, Keamanan, Database & Build Debug Terverifikasi Penuh; Physical Device & FCM berstatus NOT VERIFIED)**

Aplikasi Flutter Pet Owner (`mobile`) terbukti berkomunikasi penuh end-to-end dengan Laravel 12 REST API + MySQL `vetclinic_db`, seluruh bug kontrak payload nyata yang ditemukan saat live testing telah diperbaiki dan diverifikasi ulang (`flutter analyze` bersih, `13/13` test Mobile lulus, `36/36` test Backend lulus, Pint lulus, `app-debug.apk` terkompilasi). Uji langsung pada perangkat fisik **Vivo Y28 (Android 14 / API 34)** dan konfigurasi `google-services.json` tetap wajib dijalankan segera setelah perangkat terhubung melalui ADB sebelum rilis produksi.

