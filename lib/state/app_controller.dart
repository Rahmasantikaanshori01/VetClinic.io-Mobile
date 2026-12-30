import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/network/api_client.dart';
import '../core/storage/token_storage.dart';
import '../models/models.dart';
import '../repositories/auth_repository.dart';
import '../repositories/billing_repository.dart';
import '../repositories/clinic_booking_repository.dart';
import '../repositories/engagement_repository.dart';
import '../repositories/health_repository.dart';
import '../repositories/pet_repository.dart';

/// Application-wide state & orchestration layer coordinating repositories,
/// active user session, cached lists, selected details, and queue polling.
class AppController extends ChangeNotifier {
  AppController({
    TokenStorage? tokenStorage,
    VetApiClient? apiClient,
    PushTokenProvider? pushTokenProvider,
    VoidCallback? onSessionExpired,
    ValueChanged<String>? onThemeSynced,
  }) : _onSessionExpired = onSessionExpired,
       _onThemeSynced = onThemeSynced {
    this.tokenStorage = tokenStorage ?? SecureTokenStorage();
    this.apiClient = apiClient ??
        VetApiClient(
          tokenStorage: this.tokenStorage,
          onUnauthorized: _handleUnauthorized,
        );
    this.apiClient.setUnauthorizedHandler(_handleUnauthorized);

    authRepo = AuthRepository(
      apiClient: this.apiClient,
      tokenStorage: this.tokenStorage,
    );
    petRepo = PetRepository(apiClient: this.apiClient);
    clinicBookingRepo = ClinicBookingRepository(apiClient: this.apiClient);
    healthRepo = HealthRepository(apiClient: this.apiClient);
    billingRepo = BillingRepository(apiClient: this.apiClient);
    engagementRepo = EngagementRepository(
      apiClient: this.apiClient,
      pushTokenProvider: pushTokenProvider,
    );
  }

  late final TokenStorage tokenStorage;
  late final VetApiClient apiClient;
  late final AuthRepository authRepo;
  late final PetRepository petRepo;
  late final ClinicBookingRepository clinicBookingRepo;
  late final HealthRepository healthRepo;
  late final BillingRepository billingRepo;
  late final EngagementRepository engagementRepo;

  VoidCallback? _onSessionExpired;
  ValueChanged<String>? _onThemeSynced;

  void bindCallbacks({
    VoidCallback? onSessionExpired,
    ValueChanged<String>? onThemeSynced,
  }) {
    _onSessionExpired = onSessionExpired;
    _onThemeSynced = onThemeSynced;
  }

  // ---- Auth & Session ----
  AuthUser? currentUser;
  bool pendingWalkinClaim = false;
  bool isRestoringSession = false;
  bool get isAuthenticated => currentUser != null;

  // ---- Operational Data ----
  PetTaxonomy taxonomy = const PetTaxonomy(
    species: ['Kucing', 'Anjing', 'Kelinci', 'Burung', 'Lainnya'],
    breeds: [],
  );
  List<Pet> pets = const [];
  List<Clinic> clinics = const [];
  List<Booking> appointments = const [];
  List<VisitHistoryItem> visitHistory = const [];
  LiveQueueState? liveQueue;
  List<MedicalRecord> medicalRecords = const [];
  List<Vaccine> vaccines = const [];
  List<Prescription> prescriptions = const [];
  List<FollowUp> followUps = const [];
  List<PaymentInvoice> invoices = const [];
  List<PaymentMethodModel> paymentMethods = const [];
  List<NotificationItem> notifications = const [];
  int unreadNotificationsCount = 0;
  List<AiConversationModel> aiConversations = const [];

  // ---- Loading & Error Flags ----
  bool loadingDashboard = false;
  bool loadingPets = false;
  bool loadingClinics = false;
  bool loadingQueue = false;
  bool loadingMedical = false;
  bool loadingBilling = false;
  bool loadingNotifications = false;
  bool loadingAi = false;

  String? dashboardError;
  String? petsError;
  String? clinicsError;
  String? queueError;
  String? medicalError;
  String? billingError;
  String? notificationsError;
  String? aiError;

  // ---- Screen Navigation Context ----
  Pet? selectedPet;
  Pet? editingPet;
  Clinic? selectedClinic;
  Booking? selectedBooking;
  MedicalRecord? selectedRecord;
  PaymentInvoice? selectedInvoice;
  PaymentRecordModel? latestSubmittedPayment;
  NotificationItem? selectedNotification;
  AiConversationModel? activeAiConversation;

  /// Optional clinic context passed from ClinicDetail -> BookingScreen.
  String? bookingPreselectedClinicId;
  bool bookingPreselectedVaccination = false;
  int? medicalFilterPetId;

  /// Auth context passed from ForgotPassword -> ResetPassword or Settings -> ChangePassword.
  String? pendingResetEmail;
  bool authenticatedPasswordChangeMode = false;

  /// Consent overrides edited in PrivacyScreen: `<petId>:<clinicId> -> bool`.
  final Map<String, bool> clinicConsentOverrides = {};

  Timer? _queueTimer;
  bool _disposed = false;

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<bool> restoreSession() async {
    isRestoringSession = true;
    _safeNotify();
    try {
      final hasToken = await authRepo.hasStoredToken();
      if (!hasToken) {
        currentUser = null;
        return false;
      }
      final user = await authRepo.me();
      currentUser = user;
      _onThemeSynced?.call(user.preferences.theme);
      await loadDashboardData();
      unawaited(engagementRepo.syncDeviceToken());
      return true;
    } on ApiException {
      currentUser = null;
      await tokenStorage.deleteToken();
      return false;
    } finally {
      isRestoringSession = false;
      _safeNotify();
    }
  }

  Future<AuthUser> login({
    required String email,
    required String password,
    String? twoFactorCode,
  }) async {
    final user = await authRepo.login(
      email: email,
      password: password,
      twoFactorCode: twoFactorCode,
    );
    currentUser = user;
    pendingWalkinClaim = false;
    _onThemeSynced?.call(user.preferences.theme);
    _safeNotify();
    await loadDashboardData();
    unawaited(engagementRepo.syncDeviceToken());
    return user;
  }

  Future<AuthSessionResult> register({
    required String name,
    required String email,
    required String phone,
    String? address,
    required String password,
    required String passwordConfirmation,
  }) async {
    final result = await authRepo.register(
      name: name,
      email: email,
      phone: phone,
      address: address,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
    currentUser = result.user;
    pendingWalkinClaim = result.pendingWalkinClaim;
    _onThemeSynced?.call(result.user.preferences.theme);
    _safeNotify();
    await loadDashboardData();
    unawaited(engagementRepo.syncDeviceToken());
    return result;
  }

  Future<String> claimWalkinProfile(String code) async {
    final msg = await authRepo.claimWalkinProfile(code);
    pendingWalkinClaim = false;
    await refreshUser();
    await refreshPets();
    await refreshAppointments();
    await refreshMedicalAll();
    _safeNotify();
    return msg;
  }

  Future<EmailVerificationDispatchResult> resendEmailVerification() async {
    final res = await authRepo.resendEmailVerification();
    _safeNotify();
    return res;
  }

  Future<void> verifyEmailToken(String token) async {
    final verifiedUser = await authRepo.verifyEmail(token);
    currentUser = verifiedUser;
    _safeNotify();
  }

  Future<void> refreshUser() async {
    final user = await authRepo.me();
    currentUser = user;
    _onThemeSynced?.call(user.preferences.theme);
    _safeNotify();
  }

  Future<AuthUser> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? address,
    UserPreferences? preferences,
    MultipartUploadFile? avatarFile,
  }) async {
    final updated = await authRepo.updateProfile(
      name: name,
      email: email,
      phone: phone,
      address: address,
      preferences: preferences,
      avatarFile: avatarFile,
    );
    if (avatarFile != null) {
      PaintingBinding.instance.imageCache.clear();
      PaintingBinding.instance.imageCache.clearLiveImages();
    }
    currentUser = updated;
    _onThemeSynced?.call(updated.preferences.theme);
    _safeNotify();
    return updated;
  }

  Future<void> logout() async {
    stopQueuePolling();
    await engagementRepo.unregisterDeviceToken();
    await authRepo.logout();
    _clearSessionData();
    _safeNotify();
  }

  void _handleUnauthorized() {
    if (currentUser == null) return;
    stopQueuePolling();
    _clearSessionData();
    _safeNotify();
    _onSessionExpired?.call();
  }

  void _clearSessionData() {
    currentUser = null;
    pendingWalkinClaim = false;
    pets = const [];
    appointments = const [];
    visitHistory = const [];
    medicalFilterPetId = null;
    bookingPreselectedClinicId = null;
    bookingPreselectedVaccination = false;
    liveQueue = null;
    medicalRecords = const [];
    vaccines = const [];
    prescriptions = const [];
    followUps = const [];
    invoices = const [];
    notifications = const [];
    unreadNotificationsCount = 0;
    aiConversations = const [];
    selectedPet = null;
    editingPet = null;
    selectedBooking = null;
    selectedRecord = null;
    selectedInvoice = null;
    latestSubmittedPayment = null;
    selectedNotification = null;
    activeAiConversation = null;
  }

  // ---- Orchestrated Data Loaders ----

  Future<void> loadDashboardData() async {
    loadingDashboard = true;
    dashboardError = null;
    _safeNotify();

    try {
      await Future.wait([
        refreshPets(),
        refreshAppointments(),
        refreshVisitHistory(),
        refreshClinics(),
        refreshNotifications(),
        refreshLiveQueue(),
        refreshBilling(),
      ]);
    } on ApiException catch (e) {
      dashboardError = e.displayMessage;
    } finally {
      loadingDashboard = false;
      _safeNotify();
    }
  }

  Future<void> refreshTaxonomy() async {
    try {
      taxonomy = await petRepo.fetchTaxonomy();
      _safeNotify();
    } catch (_) {
      // Keep default species fallback if taxonomy lookup fails transiently.
    }
  }

  Future<void> refreshPets() async {
    loadingPets = true;
    petsError = null;
    _safeNotify();
    try {
      pets = await petRepo.fetchPets();
      if (selectedPet != null) {
        final match = pets.where((p) => p.id == selectedPet!.id);
        selectedPet = match.isNotEmpty ? match.first : null;
      }
      if (selectedPet == null && pets.isNotEmpty) {
        selectedPet = pets.first;
      }
    } on ApiException catch (e) {
      petsError = e.displayMessage;
    } finally {
      loadingPets = false;
      _safeNotify();
    }
  }

  Future<Pet> createOrUpdatePet({
    int? editingPetId,
    required String name,
    required String speciesName,
    String? breedName,
    String? sex,
    String? birthDate,
    double? weightKg,
    String? conditionStatus,
    String? microchipNumber,
    String? allergiesNotes,
    String? specialNotes,
    MultipartUploadFile? photoFile,
  }) async {
    final saved = editingPetId == null
        ? await petRepo.createPet(
            name: name,
            speciesName: speciesName,
            breedName: breedName,
            sex: sex,
            birthDate: birthDate,
            weightKg: weightKg,
            conditionStatus: conditionStatus,
            microchipNumber: microchipNumber,
            allergiesNotes: allergiesNotes,
            specialNotes: specialNotes,
            photoFile: photoFile,
          )
        : await petRepo.updatePet(
            editingPetId,
            name: name,
            speciesName: speciesName,
            breedName: breedName,
            sex: sex,
            birthDate: birthDate,
            weightKg: weightKg,
            conditionStatus: conditionStatus,
            microchipNumber: microchipNumber,
            allergiesNotes: allergiesNotes,
            specialNotes: specialNotes,
            photoFile: photoFile,
          );
    await refreshPets();
    selectedPet = saved;
    _safeNotify();
    return saved;
  }

  Future<void> deletePet(int petId) async {
    await petRepo.deletePet(petId);
    if (selectedPet?.numericId == petId) {
      selectedPet = null;
    }
    await refreshPets();
  }

  Future<void> updatePetConsent({
    required int petId,
    required int clinicId,
    required bool shareMedicalRecords,
  }) async {
    await petRepo.updateClinicConsent(
      petId: petId,
      clinicId: clinicId,
      shareMedicalRecords: shareMedicalRecords,
    );
    clinicConsentOverrides['$petId:$clinicId'] = shareMedicalRecords;
    _safeNotify();
  }

  Future<void> refreshClinics({
    String? search,
    bool? vaccinationOnly,
  }) async {
    loadingClinics = true;
    clinicsError = null;
    _safeNotify();
    try {
      final res = await clinicBookingRepo.fetchClinics(
        search: search,
        vaccinationOnly: vaccinationOnly,
      );
      clinics = res.items;
      if (selectedClinic != null) {
        final match = clinics.where((c) => c.id == selectedClinic!.id);
        if (match.isNotEmpty) {
          final fresh = match.first;
          selectedClinic = selectedClinic!.services.isNotEmpty
              ? Clinic(
                  id: fresh.id,
                  code: fresh.code,
                  name: fresh.name,
                  branchName: fresh.branchName,
                  address: fresh.address,
                  city: fresh.city,
                  province: fresh.province,
                  phone: fresh.phone,
                  email: fresh.email,
                  description: fresh.description,
                  status: fresh.status,
                  hasVaccination: fresh.hasVaccination,
                  isOpenNow: fresh.isOpenNow,
                  operatingStatusLabel: fresh.operatingStatusLabel,
                  doctorsCount: fresh.doctorsCount,
                  services: fresh.services.isNotEmpty
                      ? fresh.services
                      : selectedClinic!.services,
                  operatingHours: fresh.operatingHours.isNotEmpty
                      ? fresh.operatingHours
                      : selectedClinic!.operatingHours,
                  doctorSchedules: fresh.doctorSchedules.isNotEmpty
                      ? fresh.doctorSchedules
                      : selectedClinic!.doctorSchedules,
                )
              : fresh;
        }
      }
    } on ApiException catch (e) {
      clinicsError = e.displayMessage;
    } finally {
      loadingClinics = false;
      _safeNotify();
    }
  }

  Future<Clinic> loadClinicDetail(int clinicId) async {
    final detail = await clinicBookingRepo.fetchClinicDetail(clinicId);
    selectedClinic = detail;
    _safeNotify();
    return detail;
  }

  Future<void> refreshAppointments() async {
    try {
      final res = await clinicBookingRepo.fetchAppointments();
      appointments = res.items;
      if (selectedBooking != null) {
        final match = appointments.where((b) => b.id == selectedBooking!.id);
        if (match.isNotEmpty) {
          selectedBooking = match.first;
        }
      }
      _safeNotify();
    } on ApiException catch (e) {
      dashboardError = e.displayMessage;
      _safeNotify();
    }
  }

  Future<void> refreshVisitHistory({int? petId}) async {
    try {
      final res = await healthRepo.fetchVisitHistory(petId: petId);
      visitHistory = res.items;
      _safeNotify();
    } on ApiException {
      // Optional endpoint gracefully handled alongside appointments
    }
  }

  Future<Booking> createAppointment({
    required int clinicId,
    required int petId,
    required int clinicServiceId,
    int? doctorClinicUserId,
    required String appointmentDate,
    required String appointmentTime,
    required String complaint,
    String? notes,
    required bool consentMedicalAccess,
  }) async {
    final booking = await clinicBookingRepo.createAppointment(
      clinicId: clinicId,
      petId: petId,
      clinicServiceId: clinicServiceId,
      doctorClinicUserId: doctorClinicUserId,
      appointmentDate: appointmentDate,
      appointmentTime: appointmentTime,
      complaint: complaint,
      notes: notes,
      consentMedicalAccess: consentMedicalAccess,
    );
    selectedBooking = booking;
    bookingPreselectedClinicId = null;
    bookingPreselectedVaccination = false;
    await refreshAppointments();
    await refreshVisitHistory();
    await refreshLiveQueue();
    _safeNotify();
    return booking;
  }

  List<Booking> get activeQueueBookings {
    final byId = <String, Booking>{};
    for (final b in liveQueue?.upcomingBookings ?? const <Booking>[]) {
      if (b.isActive) {
        byId[b.id] = b;
      }
    }
    for (final b in appointments) {
      if (b.isActive && !byId.containsKey(b.id)) {
        byId[b.id] = b;
      }
    }
    return byId.values.toList(growable: false);
  }

  Future<void> refreshQueueAndBookings() async {
    await Future.wait([
      refreshLiveQueue(),
      refreshAppointments(),
    ]);
  }

  Future<Booking> cancelAppointment(int id, {String? reason}) async {
    final updated = await clinicBookingRepo.cancelAppointment(id, reason: reason);
    selectedBooking = updated;
    await refreshAppointments();
    await refreshLiveQueue();
    _safeNotify();
    return updated;
  }

  Future<Booking> rescheduleAppointment(
    int id, {
    required String appointmentDate,
    required String appointmentTime,
  }) async {
    final updated = await clinicBookingRepo.rescheduleAppointment(
      id,
      appointmentDate: appointmentDate,
      appointmentTime: appointmentTime,
    );
    selectedBooking = updated;
    await refreshAppointments();
    _safeNotify();
    return updated;
  }

  Future<void> refreshLiveQueue() async {
    loadingQueue = true;
    queueError = null;
    _safeNotify();
    try {
      liveQueue = await clinicBookingRepo.fetchLiveQueue(
        myOwnerId: currentUser?.petOwnerId,
      );
    } on ApiException catch (e) {
      queueError = e.displayMessage;
    } finally {
      loadingQueue = false;
      _safeNotify();
    }
  }

  void startQueuePolling() {
    _queueTimer?.cancel();
    _queueTimer = Timer.periodic(
      AppConstants.queuePollingInterval,
      (_) => refreshQueueAndBookings(),
    );
  }

  void stopQueuePolling() {
    _queueTimer?.cancel();
    _queueTimer = null;
  }

  Future<void> refreshMedicalAll({int? petId}) async {
    loadingMedical = true;
    medicalError = null;
    _safeNotify();
    try {
      final results = await Future.wait([
        healthRepo.fetchMedicalRecords(petId: petId),
        healthRepo.fetchVaccinations(petId: petId),
        healthRepo.fetchPrescriptions(),
        healthRepo.fetchFollowUps(petId: petId),
        healthRepo.fetchVisitHistory(petId: petId),
      ]);
      medicalRecords = (results[0] as PaginatedResult<MedicalRecord>).items;
      vaccines = results[1] as List<Vaccine>;
      prescriptions = (results[2] as PaginatedResult<Prescription>).items;
      followUps = results[3] as List<FollowUp>;
      visitHistory = (results[4] as PaginatedResult<VisitHistoryItem>).items;
    } on ApiException catch (e) {
      medicalError = e.displayMessage;
    } finally {
      loadingMedical = false;
      _safeNotify();
    }
  }

  Future<MedicalRecord> loadMedicalRecordDetail(int recordId) async {
    final record = await healthRepo.fetchMedicalRecordDetail(recordId);
    selectedRecord = record;
    _safeNotify();
    return record;
  }

  Future<Uint8List> downloadAttachment(MedicalAttachment attachment) {
    return healthRepo.downloadAttachmentBytes(attachment);
  }

  Future<void> refreshBilling() async {
    loadingBilling = true;
    billingError = null;
    _safeNotify();
    try {
      final invRes = await billingRepo.fetchInvoices();
      invoices = invRes.items;
      if (selectedInvoice != null) {
        final match = invoices.where((i) => i.id == selectedInvoice!.id);
        if (match.isNotEmpty) {
          selectedInvoice = match.first;
        }
      }
      if (paymentMethods.isEmpty) {
        paymentMethods = await billingRepo.fetchPaymentMethods();
      }
    } on ApiException catch (e) {
      billingError = e.displayMessage;
    } finally {
      loadingBilling = false;
      _safeNotify();
    }
  }

  Future<PaymentInvoice> loadInvoiceDetail(int invoiceId) async {
    final inv = await billingRepo.fetchInvoiceDetail(invoiceId);
    selectedInvoice = inv;
    if (paymentMethods.isEmpty) {
      try {
        paymentMethods = await billingRepo.fetchPaymentMethods();
      } catch (_) {}
    }
    _safeNotify();
    return inv;
  }

  Future<PaymentRecordModel> submitPayment({
    required int invoiceId,
    required String paymentMethodCode,
    double? amount,
    String? approvalReference,
  }) async {
    final payment = await billingRepo.submitOwnerPayment(
      invoiceId: invoiceId,
      paymentMethodCode: paymentMethodCode,
      amount: amount,
      approvalReference: approvalReference,
    );
    latestSubmittedPayment = payment;
    await loadInvoiceDetail(invoiceId);
    await refreshBilling();
    _safeNotify();
    return payment;
  }

  Future<void> refreshNotifications() async {
    loadingNotifications = true;
    notificationsError = null;
    _safeNotify();
    try {
      final page = await engagementRepo.fetchNotifications();
      notifications = page.items;
      unreadNotificationsCount = page.unreadCount;
    } on ApiException catch (e) {
      notificationsError = e.displayMessage;
    } finally {
      loadingNotifications = false;
      _safeNotify();
    }
  }

  Future<void> markNotificationRead(NotificationItem item) async {
    selectedNotification = item;
    final numId = item.numericId;
    if (item.isUnread && numId != null) {
      try {
        await engagementRepo.markNotificationRead(numId);
        notifications = notifications
            .map((n) => n.id == item.id
                ? n.copyWith(isUnread: false)
                : n)
            .toList(growable: false);
        unreadNotificationsCount =
            notifications.where((n) => n.isUnread).length;
        selectedNotification = item.copyWith(isUnread: false);
      } catch (_) {}
    }
    _safeNotify();
  }

  Future<void> markAllNotificationsRead() async {
    await engagementRepo.markAllNotificationsRead();
    notifications = notifications
        .map((n) => n.copyWith(isUnread: false))
        .toList(growable: false);
    unreadNotificationsCount = 0;
    _safeNotify();
  }

  Future<void> refreshAiConversations() async {
    loadingAi = true;
    aiError = null;
    _safeNotify();
    try {
      aiConversations = await engagementRepo.fetchAiConversations();
      if (activeAiConversation != null) {
        final match = aiConversations
            .where((c) => c.id == activeAiConversation!.id);
        if (match.isNotEmpty && activeAiConversation!.messages.isEmpty) {
          activeAiConversation = await engagementRepo
              .fetchAiConversationDetail(activeAiConversation!.id);
        }
      }
    } on ApiException catch (e) {
      aiError = e.displayMessage;
    } finally {
      loadingAi = false;
      _safeNotify();
    }
  }

  Future<AiConversationModel> openAiConversation(int conversationId) async {
    final conv =
        await engagementRepo.fetchAiConversationDetail(conversationId);
    activeAiConversation = conv;
    _safeNotify();
    return conv;
  }

  Future<AiConversationModel> sendAiMessage({
    int? conversationId,
    int? petId,
    required String message,
    bool? usePetProfile,
    bool? useMedicalHistory,
  }) async {
    final conv = await engagementRepo.sendAiChat(
      conversationId: conversationId,
      petId: petId,
      message: message,
      usePetProfile: usePetProfile,
      useMedicalHistory: useMedicalHistory,
    );
    final previousMessages =
        (conversationId != null && activeAiConversation?.id == conversationId)
            ? activeAiConversation!.messages
            : const <AIMessage>[];
    if (previousMessages.isNotEmpty &&
        conv.messages.length <= 2 &&
        conv.messages.every((m) =>
            previousMessages.every((old) => old.id == null || old.id != m.id))) {
      activeAiConversation =
          conv.copyWith(messages: [...previousMessages, ...conv.messages]);
    } else {
      activeAiConversation = conv;
    }
    await refreshAiConversations();
    _safeNotify();
    return activeAiConversation!;
  }

  Future<AiConversationModel> updateAiConsent(
    int conversationId, {
    bool? usePetProfile,
    bool? useMedicalHistory,
  }) async {
    final updated = await engagementRepo.updateAiConsent(
      conversationId,
      usePetProfile: usePetProfile,
      useMedicalHistory: useMedicalHistory,
    );
    final merged = (updated.messages.isEmpty &&
            activeAiConversation?.id == updated.id &&
            activeAiConversation!.messages.isNotEmpty)
        ? updated.copyWith(messages: activeAiConversation!.messages)
        : updated;
    activeAiConversation = merged;
    await refreshAiConversations();
    _safeNotify();
    return merged;
  }

  Future<void> deleteAiConversation(int conversationId) async {
    await engagementRepo.deleteAiConversation(conversationId);
    if (activeAiConversation?.id == conversationId) {
      activeAiConversation = null;
    }
    await refreshAiConversations();
  }

  Future<void> clearAllAiConversations() async {
    await engagementRepo.clearAllAiConversations();
    activeAiConversation = null;
    aiConversations = const [];
    _safeNotify();
  }

  @override
  void dispose() {
    _disposed = true;
    stopQueuePolling();
    super.dispose();
  }
}

class AppStateScope extends InheritedNotifier<AppController> {
  const AppStateScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'No AppStateScope found in widget tree');
    return scope!.notifier!;
  }

  static AppController? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppStateScope>()?.notifier;
  }
}

