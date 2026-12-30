# VetClinic.io — Phase 12: Flutter Mobile Pet Owner Integration Report

**Tanggal:** 2026-12-14  
**Workspace Mobile:** `E:\Traspac\VetClinic.io\mobile`  
**Backend API:** Laravel 12 REST API (`/api/v1`) di `E:\Traspac\VetClinic.io\website\backend`  
**Role Terintegrasi:** Pet Owner (`pet-owner`)

---

## 1. Ringkasan Eksekutif

Aplikasi Flutter mobile Pet Owner (`mobile`) telah diintegrasikan secara menyeluruh dengan Laravel 12 REST API (`/api/v1`). Seluruh ketergantungan pada data dummy (`MockData` / `lib/data/mock_data.dart`) telah dihapus dari alur operasional dan digantikan oleh arsitektur `VetApiClient` -> Repository Layer -> `AppController` (`AppStateScope`) -> Screens dengan pemulihan sesi terenkripsi (`flutter_secure_storage`) dan preservasi tema & komponen visual existing (`AppThemes`, `CustomHeader`, `CustomBottomNav`, `CustomBadge`, `PrimaryButton`, `SecondaryButton`).

Verifikasi akhir:
- `flutter analyze --no-fatal-infos --no-fatal-warnings`: **0 errors, 0 warnings**
- `flutter test -r expanded`: **12/12 tests passed** (`api_client_and_security_test.dart`, `repositories_integration_test.dart`, `widget_flow_test.dart`)
- `flutter build apk --debug`: **Succeeded** (`build\app\outputs\flutter-apk\app-debug.apk`)

---

## 2. Inventarisasi Modul & Pemetaan API

| Modul | Screen | Endpoint Backend (`/api/v1`) | Status |
|---|---|---|---|
| Boot & Session | `SplashScreen` | `GET /auth/me` (via `SecureTokenStorage`) | Terintegrasi |
| Onboarding & Auth | `WelcomeScreen`, `LoginScreen`, `RegisterScreen`, `ForgotPasswordScreen`, `ResetPasswordScreen`, `AuthSuccessScreen` | `POST /auth/login`, `POST /auth/register`, `POST /auth/claim-walkin-profile`, `POST /auth/forgot-password`, `POST /auth/reset-password`, `PUT /auth/password`, `POST /auth/logout` | Terintegrasi |
| Dashboard | `HomeScreen` | `GET /owner/pets`, `GET /owner/appointments`, `GET /clinics`, `GET /notifications`, `GET /owner/queue/live`, `GET /owner/invoices` | Terintegrasi |
| Manajemen Hewan | `PetsListScreen`, `PetDetailScreen`, `PetFormScreen` | `GET /taxonomy/pets`, `GET/POST /owner/pets`, `GET/PUT/DELETE /owner/pets/{pet}` (termasuk upload foto multipart `_method=PUT`), `POST /owner/pets/{pet}/consents` | Terintegrasi |
| Direktori Klinik | `ClinicsScreen`, `ClinicDetailScreen` | `GET /clinics`, `GET /clinics/{clinic}` | Terintegrasi |
| Booking & Jadwal | `BookingScreen`, `BookingDetailScreen` | `GET /clinics/{clinic}/availability`, `GET/POST /owner/appointments`, `GET /owner/appointments/{appointment}`, `POST /owner/appointments/{appointment}/cancel`, `POST /owner/appointments/{appointment}/reschedule` | Terintegrasi |
| Antrean Live | `QueueScreen` | `GET /owner/queue/live` (polling terkontrol 15 detik + manual refresh) | Terintegrasi |
| Riwayat Terpadu | `HistoryScreen` | `GET /owner/appointments`, `GET /owner/medical-records`, `GET /owner/invoices` | Terintegrasi |
| RME, Vaksin, Resep & Kontrol | `MedicalScreen`, `MedicalDetailScreen`, `VaccinesScreen`, `PrescriptionsScreen`, `FollowUpsScreen` | `GET /owner/medical-records`, `GET /owner/medical-records/{record}`, `GET /owner/medical-records/{record}/attachments`, `GET /medical-attachments/{attachment}/download`, `GET /owner/vaccinations`, `GET /owner/prescriptions`, `GET /owner/follow-ups` | Terintegrasi |
| Billing & Pembayaran | `PaymentsScreen`, `PaymentCheckoutScreen`, `PaymentResultScreen`, `ReceiptScreen` | `GET /payment-methods`, `GET /owner/invoices`, `GET /owner/invoices/{invoice}`, `POST /owner/invoices/{invoice}/pay` (`202 pending`) | Terintegrasi |
| Notifikasi & Push Hook | `NotificationsScreen`, `NotificationDetailScreen` | `GET /notifications`, `POST /notifications/{id}/read`, `POST /notifications/read-all`, `POST/DELETE /notifications/device-tokens` | Terintegrasi |
| Tanya AI | `AIChatScreen`, `AIHistoryScreen`, `AISettingsScreen` | `GET /owner/ai/conversations`, `GET /owner/ai/conversations/{id}`, `POST /owner/ai/chat`, `PATCH /owner/ai/conversations/{id}/consent`, `DELETE /owner/ai/conversations/{id}`, `DELETE /owner/ai/conversations` | Terintegrasi |
| Profil & Pengaturan | `ProfileScreen`, `ProfileEditScreen`, `SettingsScreen`, `ThemesScreen`, `PreferenceScreen`, `PrivacyScreen`, `UIStatesScreen` | `PUT /auth/profile` (termasuk upload avatar & sync `preferences`), `PUT /auth/password`, `POST /auth/logout-other-sessions`, `POST /owner/pets/{pet}/consents` | Terintegrasi |

---

## 3. Arsitektur Integrasi Mobile

### 3.1 Konfigurasi & Environment
- File: `lib/core/constants/app_constants.dart`
- `apiBaseUrl`: memakai `--dart-define=API_BASE_URL=...` dengan default `http://10.0.2.2:8000/api/v1` untuk Android emulator.
- `enableFcmPush`: memakai `--dart-define=ENABLE_FCM=false` secara default agar aman saat kredensial Firebase belum dibundel.
- `android/app/src/main/AndroidManifest.xml`: menambahkan izin `android.permission.INTERNET` tanpa membuka `usesCleartextTraffic` pada build rilis.
- `android/app/src/debug/AndroidManifest.xml`: mengaktifkan `android:usesCleartextTraffic="true"` khusus build debug lokal.

### 3.2 Penyimpanan Aman & HTTP Client
- `lib/core/storage/token_storage.dart`:
  - `TokenStorage` abstrak dengan `SecureTokenStorage` berbasis `FlutterSecureStorage` (OS Keystore/Keychain) dan `InMemoryTokenStorage` untuk pengujian terisolasi. Token Sanctum tidak pernah disimpan di `SharedPreferences`.
- `lib/core/network/api_client.dart`:
  - `VetApiClient` menyuntikkan header `Accept: application/json` dan `Authorization: Bearer <token>`, mem-parse envelope Laravel (`success`, `message`, `data`, `meta`, `errors`), memetakan status `401`, `403`, `404`, `409`, `422`, `429`, dan error jaringan (`TimeoutException`, `SocketException`), menyediakan `getBytes` terautentikasi untuk lampiran medis, `sendMultipart` (`POST` + `_method=PUT` untuk kompatibilitas Laravel PHP multipart), serta retry aman 1x khusus `GET`.
  - Respons `401` otomatis menghapus token dari `TokenStorage` dan memicu callback pengalihan ke layar login.

### 3.3 Model, Repository, dan State Management
- Model JSON-safe pada `lib/models/models.dart`.
- Pemisahan repository pada `lib/repositories/`:
  - `auth_repository.dart`
  - `pet_repository.dart`
  - `clinic_booking_repository.dart`
  - `health_repository.dart`
  - `billing_repository.dart`
  - `engagement_repository.dart`
- Koordinasi state aplikasi terpusat pada `AppController` & `AppStateScope` (`lib/state/app_controller.dart`).

---

## 4. Keamanan, Privasi, dan Integritas Workflow

1. **Isolasi Role Pet Owner:** `AuthRepository.login` mengirim `expected_role: 'pet-owner'` dan memvalidasi role user agar akun staf/dokter/admin klinik ditolak dengan `403` pada aplikasi mobile.
2. **Walk-in Claim Verification:** Registrasi tidak menautkan profil walk-in secara otomatis tanpa verifikasi; bila backend menandai `pending_walkin_claim: true`, aplikasi menampilkan dialog verifikasi kode OTP menuju `POST /auth/claim-walkin-profile`.
3. **Privasi Rekam Medis & Lampiran:** `MedicalRecord.fromJson` tidak membaca maupun merender `internal_notes`. Unduhan lampiran medis menggunakan `GET /medical-attachments/{id}/download` dengan header `Authorization: Bearer` (bukan token di URL).
4. **Pembayaran Jujur (`pending`):** Pengajuan pembayaran QRIS/Transfer melalui `POST /owner/invoices/{id}/pay` menerima respons `202` dengan status `pending` dan menampilkan layar **"Menunggu Verifikasi Kasir"**. Aplikasi tidak pernah memalsukan status lunas secara lokal; metode tunai diarahkan ke kasir klinik.
5. **Login Google & Push FCM (Batasan Jujur):**
   - Tombol Google pada layar login menampilkan pemberitahuan jujur bahwa OAuth Google belum dikonfigurasi pada server (tidak mem-bypass login).
   - File `google-services.json` dan Firebase SDK tidak dibundel; integrasi token FCM dijembatani lewat `PushTokenProvider` aman dan API `notifications/device-tokens` siap pakai ketika `ENABLE_FCM=true` diaktifkan beserta konfigurasi Firebase resmi.

---

## 5. Penyesuaian Toolchain Build Android

Untuk menyelaraskan project dengan Flutter SDK `3.50.2` dan cache lokal:
- `android/gradle/wrapper/gradle-wrapper.properties`: wrapper diselaraskan ke `gradle-9.5.0-all.zip`.
- `android/settings.gradle.kts`: `com.android.application` `9.3.1` dan `org.jetbrains.kotlin.android` `2.4.20`.
- `android/app/build.gradle.kts`: migrasi `kotlinOptions { jvmTarget }` ke DSL modern `kotlin { compilerOptions { jvmTarget = JvmTarget.JVM_17 } }`.
- `android/gradle.properties`: penambahan `kotlin.incremental=false` untuk mencegah lock file cache incremental Kotlin 2.4 di Windows saat kompilasi plugin (`image_picker_android`).

---

## 6. Hasil Pengujian & Build

### 6.1 Static Analysis
```text
flutter analyze --no-fatal-infos --no-fatal-warnings
```
- **Hasil:** Exit code `0`, **0 errors, 0 warnings** (41 lint `info` non-fatal berasal dari info SDK `flutter/material.dart` / preferensi style null-aware).

### 6.2 Automated Tests (`flutter test -r expanded`)
Seluruh **12 test** lulus (`+12: All tests passed!`):
- `test/api_client_and_security_test.dart` (6 tests): injeksi Bearer token tanpa bocor ke URL, auto-clear & redirect `401`, mapping error `422/403/409/429`, retry `GET` vs non-retry `POST`, penolakan akun staf pada login Pet Owner, proteksi `internal_notes`, serta unduhan lampiran medis terautentikasi.
- `test/repositories_integration_test.dart` (4 tests): alur `AuthRepository` (`login`, `register` dengan `pending_walkin_claim`, `claimWalkinProfile`, `changePassword`, `logout`), `PetRepository` (multipart `_method=PUT`, consent, delete), `ClinicBookingRepository` & `BillingRepository` (clinics, availability, create appointment, live queue, serta `202 pending` pada owner payment), `EngagementRepository` & `HealthRepository` (notifications, device token register/unregister, Tanya AI chat, vaccines, prescriptions).
- `test/widget_flow_test.dart` (2 tests): uji E2E widget boot Splash -> Welcome -> Login -> Home dengan data hewan terautentikasi, serta pemulihan sesi terautentikasi -> Tagihan -> Checkout -> layar "Menunggu Verifikasi Kasir".

### 6.3 Android Build
```text
flutter build apk --debug
```
- **Hasil:** Exit code `0` -> `build\app\outputs\flutter-apk\app-debug.apk`.

