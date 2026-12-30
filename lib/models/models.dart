import '../core/network/api_client.dart';

int _asInt(dynamic v, [int fallback = 0]) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v?.toString() ?? '') ?? fallback;
}

int? _asNullableInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

double? _asNullableDouble(dynamic v) {
  if (v == null) return null;
  if (v is double) return v;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

double _asDouble(dynamic v, [double fallback = 0]) {
  return _asNullableDouble(v) ?? fallback;
}

bool _asBool(dynamic v, [bool fallback = false]) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  final s = v?.toString().trim().toLowerCase();
  if (s == 'true' || s == '1') return true;
  if (s == 'false' || s == '0') return false;
  return fallback;
}

String _asString(dynamic v, [String fallback = '']) {
  if (v == null) return fallback;
  return v.toString();
}

String? _asNullableString(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  return s.isEmpty ? null : s;
}

String _formatDateOnly(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(trimmed)) {
    return trimmed;
  }
  if (trimmed.contains('T') || trimmed.endsWith('Z') || trimmed.contains(' ')) {
    final parsed = DateTime.tryParse(trimmed);
    if (parsed != null) {
      final local = parsed.toLocal();
      final mm = local.month.toString().padLeft(2, '0');
      final dd = local.day.toString().padLeft(2, '0');
      return '${local.year}-$mm-$dd';
    }
  }
  return trimmed.length >= 10 ? trimmed.substring(0, 10) : trimmed;
}

Map<String, dynamic> _asMap(dynamic v) {
  if (v is Map<String, dynamic>) return v;
  if (v is Map) {
    return v.map((k, val) => MapEntry(k.toString(), val));
  }
  return <String, dynamic>{};
}

List<Map<String, dynamic>> _asMapList(dynamic v) {
  if (v is List) {
    return v.map(_asMap).toList(growable: false);
  }
  return const [];
}

/// Nested user preferences persisted via `PUT /auth/profile`.
class NotificationPreferences {
  const NotificationPreferences({
    this.booking = true,
    this.vaccine = true,
    this.followup = true,
    this.queue = true,
    this.payment = true,
  });

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      booking: _asBool(json['booking'], true),
      vaccine: _asBool(json['vaccine'], true),
      followup: _asBool(json['followup'], true),
      queue: _asBool(json['queue'], true),
      payment: _asBool(json['payment'], true),
    );
  }

  final bool booking;
  final bool vaccine;
  final bool followup;
  final bool queue;
  final bool payment;

  Map<String, dynamic> toJson() => {
        'booking': booking,
        'vaccine': vaccine,
        'followup': followup,
        'queue': queue,
        'payment': payment,
      };

  NotificationPreferences copyWith({
    bool? booking,
    bool? vaccine,
    bool? followup,
    bool? queue,
    bool? payment,
  }) {
    return NotificationPreferences(
      booking: booking ?? this.booking,
      vaccine: vaccine ?? this.vaccine,
      followup: followup ?? this.followup,
      queue: queue ?? this.queue,
      payment: payment ?? this.payment,
    );
  }
}

class PrivacyPreferences {
  const PrivacyPreferences({
    this.shareMedicalRecords = true,
    this.aiContext = true,
    this.healthReminder = true,
  });

  factory PrivacyPreferences.fromJson(Map<String, dynamic> json) {
    return PrivacyPreferences(
      shareMedicalRecords: _asBool(json['share_medical_records'], true),
      aiContext: _asBool(json['ai_context'], true),
      healthReminder: _asBool(json['health_reminder'], true),
    );
  }

  final bool shareMedicalRecords;
  final bool aiContext;
  final bool healthReminder;

  Map<String, dynamic> toJson() => {
        'share_medical_records': shareMedicalRecords,
        'ai_context': aiContext,
        'health_reminder': healthReminder,
      };

  PrivacyPreferences copyWith({
    bool? shareMedicalRecords,
    bool? aiContext,
    bool? healthReminder,
  }) {
    return PrivacyPreferences(
      shareMedicalRecords: shareMedicalRecords ?? this.shareMedicalRecords,
      aiContext: aiContext ?? this.aiContext,
      healthReminder: healthReminder ?? this.healthReminder,
    );
  }
}

class UserPreferences {
  const UserPreferences({
    this.theme = 'light',
    this.language = 'id',
    this.notifications = const NotificationPreferences(),
    this.privacy = const PrivacyPreferences(),
  });

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      theme: _asString(json['theme'], 'light'),
      language: _asString(json['language'], 'id'),
      notifications:
          NotificationPreferences.fromJson(_asMap(json['notifications'])),
      privacy: PrivacyPreferences.fromJson(_asMap(json['privacy'])),
    );
  }

  final String theme;
  final String language;
  final NotificationPreferences notifications;
  final PrivacyPreferences privacy;

  Map<String, dynamic> toJson() => {
        'theme': theme,
        'language': language,
        'notifications': notifications.toJson(),
        'privacy': privacy.toJson(),
      };

  UserPreferences copyWith({
    String? theme,
    String? language,
    NotificationPreferences? notifications,
    PrivacyPreferences? privacy,
  }) {
    return UserPreferences(
      theme: theme ?? this.theme,
      language: language ?? this.language,
      notifications: notifications ?? this.notifications,
      privacy: privacy ?? this.privacy,
    );
  }
}

/// Authenticated Pet Owner profile (`UserResource`).
class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.initials,
    required this.email,
    required this.phone,
    required this.address,
    this.avatarUrl,
    required this.status,
    required this.twoFactorEnabled,
    this.emailVerifiedAt,
    required this.preferences,
    required this.globalRoles,
    this.petOwnerId,
  });

  factory AuthUser.fromJson(
    Map<String, dynamic> json, {
    String? Function(String?)? resolveMediaUrl,
  }) {
    final rawRoles = json['global_roles'];
    final roles = rawRoles is List
        ? rawRoles.map((e) => e.toString()).toList(growable: false)
        : const <String>[];
    final rawAvatar = _asNullableString(json['avatar_url']);
    return AuthUser(
      id: _asInt(json['id']),
      name: _asString(json['name']),
      initials: _asString(json['initials'], 'PO'),
      email: _asString(json['email']),
      phone: _asString(json['phone']),
      address: _asString(json['address']),
      avatarUrl: resolveMediaUrl != null ? resolveMediaUrl(rawAvatar) : rawAvatar,
      status: _asString(json['status'], 'active'),
      twoFactorEnabled: _asBool(json['two_factor_enabled']),
      emailVerifiedAt: _asNullableString(json['email_verified_at']),
      preferences: UserPreferences.fromJson(_asMap(json['preferences'])),
      globalRoles: roles,
      petOwnerId: _asNullableInt(json['pet_owner_id']),
    );
  }

  final int id;
  final String name;
  final String initials;
  final String email;
  final String phone;
  final String address;
  final String? avatarUrl;
  final String status;
  final bool twoFactorEnabled;
  final String? emailVerifiedAt;
  final UserPreferences preferences;
  final List<String> globalRoles;
  final int? petOwnerId;

  bool get isEmailVerified => emailVerifiedAt != null;

  bool get isPetOwner =>
      globalRoles.contains('pet-owner') || petOwnerId != null;

  String get firstName {
    final parts = name.trim().split(RegExp(r'\s+'));
    return parts.isEmpty || parts.first.isEmpty ? name : parts.first;
  }
}

class EmailVerificationDispatchResult {
  const EmailVerificationDispatchResult({
    required this.emailVerified,
    required this.smtpConfigured,
    required this.mailStatus,
    this.expiresAt,
    this.message = '',
  });

  factory EmailVerificationDispatchResult.fromJson(
    Map<String, dynamic> json, {
    String message = '',
  }) {
    return EmailVerificationDispatchResult(
      emailVerified: _asBool(json['email_verified']),
      smtpConfigured: _asBool(json['smtp_configured']),
      mailStatus: _asString(json['mail_status'], 'smtp_not_configured'),
      expiresAt: _asNullableString(json['expires_at']),
      message: message,
    );
  }

  final bool emailVerified;
  final bool smtpConfigured;
  final String mailStatus;
  final String? expiresAt;
  final String message;
}

class AuthSessionResult {
  const AuthSessionResult({
    required this.user,
    this.pendingWalkinClaim = false,
    this.emailVerification,
  });

  final AuthUser user;
  final bool pendingWalkinClaim;
  final EmailVerificationDispatchResult? emailVerification;
}

class Pet {
  const Pet({
    required this.id,
    this.patientCode = '',
    this.petOwnerId,
    required this.name,
    required this.species,
    required this.breed,
    required this.gender,
    this.birthDate,
    required this.age,
    required this.weight,
    this.weightKg,
    required this.status,
    required this.isHealthy,
    this.allergiesNotes,
    this.specialNotes,
    this.microchipNumber,
    this.photoUrl,
    this.isActive = true,
  });

  factory Pet.fromJson(
    Map<String, dynamic> json, {
    String? Function(String?)? resolveMediaUrl,
  }) {
    final weightVal = _asNullableDouble(json['weight_kg']);
    final cond = _asString(json['condition_status'], 'Sehat');
    final condLower = cond.toLowerCase();
    final isHealthy = !condLower.contains('sakit') &&
        !condLower.contains('rawat') &&
        !condLower.contains('kritis') &&
        !condLower.contains('observasi');
    final rawPhoto = _asNullableString(json['photo_url']);

    return Pet(
      id: _asString(json['id']),
      patientCode: _asString(json['patient_code']),
      petOwnerId: _asNullableInt(json['pet_owner_id']),
      name: _asString(json['name']),
      species: _asString(json['species_name'] ?? json['species'], 'Lainnya'),
      breed: _asString(json['breed_name'] ?? json['breed'], '-'),
      gender: _asString(json['sex'] ?? json['gender'], 'Unknown'),
      birthDate: _asNullableString(json['birth_date']),
      age: _asString(json['age_label'] ?? json['age'], '-'),
      weight: weightVal != null
          ? '${weightVal.toStringAsFixed(weightVal.truncateToDouble() == weightVal ? 1 : 2)} kg'
          : '-',
      weightKg: weightVal,
      status: cond,
      isHealthy: isHealthy,
      allergiesNotes: _asNullableString(json['allergies_notes']),
      specialNotes: _asNullableString(json['special_notes']),
      microchipNumber: _asNullableString(json['microchip_number']),
      photoUrl: resolveMediaUrl != null ? resolveMediaUrl(rawPhoto) : rawPhoto,
      isActive: _asBool(json['is_active'], true),
    );
  }

  final String id;
  final String patientCode;
  final int? petOwnerId;
  final String name;
  final String species;
  final String breed;
  final String gender;
  final String? birthDate;
  final String age;
  final String weight;
  final double? weightKg;
  final String status;
  final bool isHealthy;
  final String? allergiesNotes;
  final String? specialNotes;
  final String? microchipNumber;
  final String? photoUrl;
  final bool isActive;

  int? get numericId => int.tryParse(id);

  String get emoji {
    final lower = species.toLowerCase();
    if (lower.contains('kucing') || lower.contains('cat')) return '🐱';
    if (lower.contains('anjing') || lower.contains('dog')) return '🐶';
    if (lower.contains('kelinci') || lower.contains('rabbit')) return '🐰';
    if (lower.contains('burung') || lower.contains('bird')) return '🦜';
    if (lower.contains('hamster')) return '🐹';
    if (lower.contains('reptil') || lower.contains('kura')) return '🐢';
    return '🐾';
  }
}

class PetTaxonomy {
  const PetTaxonomy({
    required this.species,
    required this.breeds,
  });

  factory PetTaxonomy.fromJson(Map<String, dynamic> json) {
    List<String> extractNames(dynamic raw) {
      if (raw is! List) return const [];
      final seen = <String>{};
      final out = <String>[];
      for (final item in raw) {
        String name = '';
        if (item is Map) {
          name = _asString(item['name']).trim();
        } else if (item != null) {
          name = item.toString().trim();
        }
        if (name.isNotEmpty && seen.add(name)) {
          out.add(name);
        }
      }
      return out;
    }

    final parsedSpecies = extractNames(json['species']);
    final parsedBreeds = extractNames(json['breeds']);
    return PetTaxonomy(
      species: parsedSpecies.isNotEmpty
          ? parsedSpecies
          : const ['Kucing', 'Anjing', 'Kelinci', 'Burung', 'Lainnya'],
      breeds: parsedBreeds,
    );
  }

  final List<String> species;
  final List<String> breeds;
}

class ClinicServiceModel {
  const ClinicServiceModel({
    required this.id,
    required this.name,
    this.category,
    this.description,
    required this.price,
    required this.durationMinutes,
    this.isVaccination = false,
  });

  factory ClinicServiceModel.fromJson(Map<String, dynamic> json) {
    return ClinicServiceModel(
      id: _asInt(json['id']),
      name: _asString(json['name']),
      category: _asNullableString(json['category']),
      description: _asNullableString(json['description']),
      price: _asDouble(json['price']),
      durationMinutes: _asInt(json['duration_minutes'], 30),
      isVaccination: _asBool(json['is_vaccination']),
    );
  }

  final int id;
  final String name;
  final String? category;
  final String? description;
  final double price;
  final int durationMinutes;
  final bool isVaccination;

  String get formattedPrice => 'Rp ${_formatCurrency(price)}';
}

class OperatingHourModel {
  const OperatingHourModel({
    required this.dayOfWeek,
    required this.dayLabel,
    this.openTime,
    this.closeTime,
    required this.isClosed,
  });

  factory OperatingHourModel.fromJson(Map<String, dynamic> json) {
    return OperatingHourModel(
      dayOfWeek: _asInt(json['day_of_week']),
      dayLabel: _asString(json['day_label']),
      openTime: _asNullableString(json['open_time']),
      closeTime: _asNullableString(json['close_time']),
      isClosed: _asBool(json['is_closed']),
    );
  }

  final int dayOfWeek;
  final String dayLabel;
  final String? openTime;
  final String? closeTime;
  final bool isClosed;

  String get displayHours =>
      isClosed || openTime == null || closeTime == null
          ? 'Tutup'
          : '${_shortTime(openTime!)} - ${_shortTime(closeTime!)} WIB';
}

class DoctorScheduleModel {
  const DoctorScheduleModel({
    required this.clinicUserId,
    required this.doctorName,
    this.specialization,
    this.dayOfWeek,
    this.startTime,
    this.endTime,
    this.shiftLabel,
    this.isAvailable = true,
  });

  factory DoctorScheduleModel.fromJson(Map<String, dynamic> json) {
    return DoctorScheduleModel(
      clinicUserId: _asInt(json['clinic_user_id']),
      doctorName: _asString(json['doctor_name'], 'Dokter Jaga'),
      specialization: _asNullableString(json['specialization']),
      dayOfWeek: _asNullableInt(json['day_of_week']),
      startTime: _asNullableString(json['start_time']),
      endTime: _asNullableString(json['end_time']),
      shiftLabel: _asNullableString(json['shift_label']),
      isAvailable: _asBool(json['is_available'], true),
    );
  }

  final int clinicUserId;
  final String doctorName;
  final String? specialization;
  final int? dayOfWeek;
  final String? startTime;
  final String? endTime;
  final String? shiftLabel;
  final bool isAvailable;

  String get displayWindow {
    if (startTime == null || endTime == null) {
      return shiftLabel ?? 'Sesuai Jadwal';
    }
    return '${_shortTime(startTime!)} - ${_shortTime(endTime!)} WIB';
  }
}

class ClinicSlot {
  const ClinicSlot({
    required this.time,
    required this.isAvailable,
  });

  factory ClinicSlot.fromJson(Map<String, dynamic> json) {
    return ClinicSlot(
      time: _asString(json['time']),
      isAvailable: _asBool(json['is_available'], false),
    );
  }

  final String time;
  final bool isAvailable;
}

class ClinicAvailability {
  const ClinicAvailability({
    required this.clinicId,
    required this.date,
    required this.isClosed,
    required this.slots,
  });

  factory ClinicAvailability.fromJson(Map<String, dynamic> json) {
    return ClinicAvailability(
      clinicId: _asInt(json['clinic_id']),
      date: _asString(json['date']),
      isClosed: _asBool(json['is_closed'], false),
      slots: _asMapList(json['slots'])
          .map(ClinicSlot.fromJson)
          .toList(growable: false),
    );
  }

  final int clinicId;
  final String date;
  final bool isClosed;
  final List<ClinicSlot> slots;
}

class Clinic {
  const Clinic({
    required this.id,
    this.code = '',
    required this.name,
    this.branchName = '',
    required this.address,
    this.city = '',
    this.province = '',
    this.phone = '',
    this.email = '',
    this.description,
    this.status = 'active',
    required this.hasVaccination,
    this.isOpenNow = false,
    this.operatingStatusLabel = '',
    this.doctorsCount = 0,
    this.services = const [],
    this.operatingHours = const [],
    this.doctorSchedules = const [],
  });

  factory Clinic.fromJson(Map<String, dynamic> json) {
    final servicesList = _asMapList(json['services'])
        .map(ClinicServiceModel.fromJson)
        .toList(growable: false);
    final hoursList = _asMapList(json['operating_hours'])
        .map(OperatingHourModel.fromJson)
        .toList(growable: false);
    final schedulesList = _asMapList(json['doctor_schedules'])
        .map(DoctorScheduleModel.fromJson)
        .toList(growable: false);

    final addr = _asString(json['address']);
    final cityVal = _asString(json['city']);
    final fullAddress = [
      if (addr.isNotEmpty) addr,
      if (cityVal.isNotEmpty && !addr.toLowerCase().contains(cityVal.toLowerCase()))
        cityVal,
    ].join(', ');

    final hasVacc = json['has_vaccination'] != null
        ? _asBool(json['has_vaccination'])
        : servicesList.any((s) => s.isVaccination);

    final statusVal = _asString(json['status'], 'active');
    final opLabel = _asString(json['operating_status_label']);
    final isOpen = json['is_open_now'] != null
        ? _asBool(json['is_open_now'])
        : statusVal == 'active' || statusVal == 'trial';

    return Clinic(
      id: _asString(json['id']),
      code: _asString(json['code'] ?? json['registration_number']),
      name: _asString(json['name']),
      branchName: _asString(json['branch_name']),
      address: fullAddress.isEmpty ? addr : fullAddress,
      city: cityVal,
      province: _asString(json['province']),
      phone: _asString(json['phone']),
      email: _asString(json['email']),
      description: _asNullableString(json['description']),
      status: statusVal,
      hasVaccination: hasVacc,
      isOpenNow: isOpen,
      operatingStatusLabel: opLabel,
      doctorsCount: _asInt(json['doctors_count']),
      services: servicesList,
      operatingHours: hoursList,
      doctorSchedules: schedulesList,
    );
  }

  final String id;
  final String code;
  final String name;
  final String branchName;
  final String address;
  final String city;
  final String province;
  final String phone;
  final String email;
  final String? description;
  final String status;
  final bool hasVaccination;
  final bool isOpenNow;
  final String operatingStatusLabel;
  final int doctorsCount;
  final List<ClinicServiceModel> services;
  final List<OperatingHourModel> operatingHours;
  final List<DoctorScheduleModel> doctorSchedules;

  int? get numericId => int.tryParse(id);

  bool get isOperational => status == 'active' || status == 'trial';

  String get displayName =>
      branchName.isNotEmpty && !name.toLowerCase().contains(branchName.toLowerCase())
          ? '$name — $branchName'
          : name;

  String get statusLabel {
    if (operatingStatusLabel.isNotEmpty) return operatingStatusLabel;
    return isOpenNow ? 'Buka' : 'Tutup';
  }

  List<String> get serviceNames =>
      services.map((s) => s.name).toList(growable: false);

  /// Distinct doctors listed for schedule/booking selection.
  List<DoctorScheduleModel> get uniqueDoctors {
    final seen = <int>{};
    final result = <DoctorScheduleModel>[];
    for (final s in doctorSchedules) {
      if (s.clinicUserId > 0 && seen.add(s.clinicUserId)) {
        result.add(s);
      }
    }
    return result;
  }
}

class Booking {
  const Booking({
    required this.id,
    required this.bookingCode,
    this.qrToken,
    required this.clinicId,
    required this.clinicName,
    required this.petId,
    required this.petName,
    this.petSpecies = '',
    this.ownerName,
    this.clinicServiceId,
    required this.serviceName,
    this.doctorClinicUserId,
    this.doctorName,
    this.queueNumber,
    this.queueStatus,
    this.queueSequence,
    required this.date,
    required this.time,
    required this.status,
    required this.complaint,
    this.notes,
    this.cancellationReason,
    this.estimatedPrice,
    this.consentMedicalAccess = true,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    final clinic = _asMap(json['clinic']);
    final pet = _asMap(json['pet']);
    final owner = _asMap(json['pet_owner']);
    final service = _asMap(json['service']);
    final doctor = _asMap(json['doctor']);
    final doctorUser = _asMap(doctor['user']);
    final queueMap = _asMap(json['queue']);

    final dateOnly = _formatDateOnly(_asString(json['appointment_date']));
    final rawTime = _asString(json['appointment_time']);
    final timeShort = _shortTime(rawTime);

    return Booking(
      id: _asString(json['id']),
      bookingCode: _asString(json['booking_number'] ?? json['booking_code']),
      qrToken: _asNullableString(json['qr_token']),
      clinicId: _asInt(json['clinic_id'] ?? clinic['id']),
      clinicName: _asString(clinic['name'] ?? json['clinic_name'], 'Klinik'),
      petId: _asInt(json['pet_id'] ?? pet['id']),
      petName: _asString(pet['name'] ?? json['pet_name'], 'Hewan'),
      petSpecies: _asString(pet['species_name']),
      ownerName: _asNullableString(
        owner['full_name'] ?? owner['name'] ?? json['owner_name'],
      ),
      clinicServiceId: _asNullableInt(json['clinic_service_id'] ?? service['id']),
      serviceName:
          _asString(service['name'] ?? json['service_name'], 'Konsultasi'),
      doctorClinicUserId:
          _asNullableInt(json['doctor_clinic_user_id'] ?? doctor['id']),
      doctorName: _asNullableString(doctorUser['name'] ?? json['doctor_name']),
      queueNumber: _asNullableString(
        queueMap['queue_number'] ?? json['queue_number'],
      ),
      queueStatus: _asNullableString(
        queueMap['status'] ?? json['queue_status'],
      ),
      queueSequence: _asNullableInt(queueMap['queue_sequence']),
      date: dateOnly,
      time: timeShort,
      status: _asString(json['status'], 'pending'),
      complaint: _asString(json['complaint']),
      notes: _asNullableString(json['notes']),
      cancellationReason: _asNullableString(json['cancellation_reason']),
      estimatedPrice: _asNullableDouble(json['estimated_price'] ?? service['price']),
      consentMedicalAccess: _asBool(json['consent_medical_access'], true),
    );
  }

  final String id;
  final String bookingCode;
  final String? qrToken;
  final int clinicId;
  final String clinicName;
  final int petId;
  final String petName;
  final String petSpecies;
  final String? ownerName;
  final int? clinicServiceId;
  final String serviceName;
  final int? doctorClinicUserId;
  final String? doctorName;
  final String? queueNumber;
  final String? queueStatus;
  final int? queueSequence;
  final String date;
  final String time;
  final String status;
  final String complaint;
  final String? notes;
  final String? cancellationReason;
  final double? estimatedPrice;
  final bool consentMedicalAccess;

  int? get numericId => int.tryParse(id);

  bool get isCancellable =>
      status == 'pending' || status == 'confirmed';

  bool get isReschedulable =>
      status == 'pending' || status == 'confirmed';

  bool get isActive =>
      status == 'pending' ||
      status == 'confirmed' ||
      status == 'checked_in' ||
      status == 'in_progress';

  bool get isQrEligible =>
      status == 'confirmed' ||
      status == 'checked_in' ||
      status == 'in_progress';

  String? get qrCheckInPayload {
    if (!isQrEligible) return null;
    final token = (qrToken ?? '').trim();
    if (token.isNotEmpty) return token;
    final code = bookingCode.trim();
    return code.isNotEmpty ? code : null;
  }

  String get queueStatusSummary {
    if (queueNumber != null && queueNumber!.isNotEmpty) {
      return 'Nomor Antrean $queueNumber';
    }
    switch (status) {
      case 'pending':
        return 'Menunggu konfirmasi klinik (nomor antrean belum terbit)';
      case 'confirmed':
        return 'Menunggu check-in (nomor antrean terbit saat scan QR)';
      case 'cancelled':
        return 'Booking dibatalkan';
      case 'completed':
        return 'Kunjungan selesai';
      case 'no_show':
        return 'Tidak hadir';
      default:
        return 'Menunggu check-in';
    }
  }

  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'Menunggu Konfirmasi';
      case 'confirmed':
        return 'Terkonfirmasi';
      case 'checked_in':
        return 'Sudah Check-In';
      case 'in_progress':
        return 'Sedang Diperiksa';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      case 'no_show':
        return 'Tidak Hadir';
      default:
        return status;
    }
  }
}

class QueueItem {
  const QueueItem({
    required this.id,
    required this.number,
    required this.queueCode,
    required this.petName,
    required this.ownerName,
    required this.clinicName,
    required this.serviceName,
    this.doctorName,
    required this.status,
    required this.isUser,
    this.priority = 'normal',
    this.qrToken,
    this.checkInTime,
  });

  factory QueueItem.fromJson(Map<String, dynamic> json, {int? myOwnerId}) {
    final pet = _asMap(json['pet']);
    final owner = _asMap(json['pet_owner']);
    final clinic = _asMap(json['clinic']);
    final appointment = _asMap(json['appointment']);
    final service = json['service'] is Map
        ? _asMap(json['service'])
        : _asMap(appointment['service']);
    final doctor = json['assigned_doctor'] is Map
        ? _asMap(json['assigned_doctor'])
        : _asMap(json['doctor']);
    final doctorUser = _asMap(doctor['user']);

    final qOwnerId = _asNullableInt(json['pet_owner_id'] ?? owner['id']);
    final qCode = _asString(json['queue_code']);
    final numVal = _asString(
      json['queue_number'],
      qCode.isNotEmpty ? qCode : '#${json['id'] ?? ''}',
    );

    return QueueItem(
      id: _asInt(json['id']),
      number: numVal,
      queueCode: qCode.isNotEmpty ? qCode : numVal,
      petName: _asString(pet['name'], 'Pasien'),
      ownerName: _asString(owner['full_name'] ?? owner['name'], ''),
      clinicName: _asString(clinic['name'], ''),
      serviceName: _asString(service['name'], 'Pemeriksaan'),
      doctorName: _asNullableString(doctorUser['name']),
      status: _asString(json['status'], 'waiting'),
      isUser: myOwnerId != null && qOwnerId != null
          ? qOwnerId == myOwnerId
          : true,
      priority: _asString(json['priority'], 'normal'),
      qrToken: _asNullableString(
        json['qr_token'] ??
            appointment['qr_token'] ??
            appointment['booking_number'] ??
            (qCode.isNotEmpty ? qCode : null),
      ),
      checkInTime: _asNullableString(json['checked_in_at']),
    );
  }

  final int id;
  final String number;
  final String queueCode;
  final String petName;
  final String ownerName;
  final String clinicName;
  final String serviceName;
  final String? doctorName;
  final String status;
  final bool isUser;
  final String priority;
  final String? qrToken;
  final String? checkInTime;

  String get statusLabel {
    switch (status) {
      case 'waiting':
      case 'waiting_triage':
        return 'Menunggu Triase';
      case 'triage':
      case 'in_triage':
        return 'Sedang Triase';
      case 'ready_for_doctor':
      case 'triage_completed':
        return 'Siap ke Dokter';
      case 'in_consultation':
      case 'called':
        return 'Sedang Diperiksa';
      case 'pharmacy':
      case 'waiting_pharmacy':
        return 'Di Farmasi';
      case 'billing_pending':
      case 'waiting_payment':
        return 'Menunggu Pembayaran';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }
}

class LiveQueueState {
  const LiveQueueState({
    this.queue,
    required this.activeQueues,
    this.upcomingBookings = const [],
    this.currentlyServing,
    required this.aheadCount,
    required this.estimatedWaitMinutes,
  });

  factory LiveQueueState.fromJson(
    Map<String, dynamic> json, {
    int? myOwnerId,
  }) {
    final mainQueueMap = _asMap(json['queue']);
    final mainQueue = mainQueueMap.isNotEmpty
        ? QueueItem.fromJson(mainQueueMap, myOwnerId: myOwnerId)
        : null;
    final activeList = _asMapList(json['active_queues'])
        .map((m) => QueueItem.fromJson(m, myOwnerId: myOwnerId))
        .toList(growable: false);
    final upcomingList = _asMapList(json['upcoming_bookings'])
        .map(Booking.fromJson)
        .toList(growable: false);
    final servingRaw = json['currently_serving'];

    return LiveQueueState(
      queue: mainQueue,
      activeQueues: activeList,
      upcomingBookings: upcomingList,
      currentlyServing: servingRaw is Map
          ? _asNullableString(servingRaw['queue_number'])
          : _asNullableString(servingRaw),
      aheadCount: _asInt(json['ahead_count']),
      estimatedWaitMinutes: _asInt(json['estimated_wait_minutes']),
    );
  }

  final QueueItem? queue;
  final List<QueueItem> activeQueues;
  final List<Booking> upcomingBookings;
  final String? currentlyServing;
  final int aheadCount;
  final int estimatedWaitMinutes;
}

class VisitHistoryItem {
  const VisitHistoryItem({
    required this.id,
    required this.visitNumber,
    required this.clinicName,
    required this.petName,
    this.doctorName,
    this.bookingNumber,
    this.queueNumber,
    required this.visitDate,
    required this.status,
    this.primaryDiagnosis,
    this.treatmentPlan,
    this.invoiceNumber,
    this.invoiceStatus,
  });

  factory VisitHistoryItem.fromJson(Map<String, dynamic> json) {
    final clinic = _asMap(json['clinic']);
    final pet = _asMap(json['pet']);
    final appt = _asMap(json['appointment']);
    final queue = _asMap(json['queue']);
    final record = _asMap(json['medical_record']);
    final invoice = _asMap(json['invoice']);
    final shortDate = _formatDateOnly(_asString(json['visit_date']));

    return VisitHistoryItem(
      id: _asInt(json['id']),
      visitNumber: _asString(json['visit_number']),
      clinicName: _asString(clinic['name'], 'Klinik Mitra'),
      petName: _asString(pet['name'], 'Hewan'),
      doctorName: _asNullableString(json['doctor_name']),
      bookingNumber: _asNullableString(appt['booking_number']),
      queueNumber: _asNullableString(queue['queue_number']),
      visitDate: shortDate,
      status: _asString(json['status'], 'triage_pending'),
      primaryDiagnosis: _asNullableString(record['primary_diagnosis']),
      treatmentPlan: _asNullableString(record['treatment_instructions'] ?? record['treatment_plan']),
      invoiceNumber: _asNullableString(invoice['invoice_number']),
      invoiceStatus: _asNullableString(invoice['status']),
    );
  }

  final int id;
  final String visitNumber;
  final String clinicName;
  final String petName;
  final String? doctorName;
  final String? bookingNumber;
  final String? queueNumber;
  final String visitDate;
  final String status;
  final String? primaryDiagnosis;
  final String? treatmentPlan;
  final String? invoiceNumber;
  final String? invoiceStatus;

  String get statusLabel {
    switch (status) {
      case 'triage_pending':
        return 'Menunggu Triase';
      case 'triage_completed':
        return 'Triase Selesai';
      case 'in_examination':
        return 'Sedang Diperiksa Dokter';
      case 'pharmacy_pending':
        return 'Menunggu Farmasi';
      case 'billing_pending':
        return 'Menunggu Pembayaran';
      case 'completed':
        return 'Kunjungan Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }
}

class MedicalAttachment {
  const MedicalAttachment({
    required this.id,
    required this.fileName,
    this.mimeType,
    this.fileSizeBytes,
    required this.downloadPath,
  });

  factory MedicalAttachment.fromJson(Map<String, dynamic> json) {
    final id = _asInt(json['id']);
    final explicitUrl = _asNullableString(json['download_url']);
    return MedicalAttachment(
      id: id,
      fileName: _asString(
        json['original_name'] ?? json['file_name'] ?? json['title'],
        'Lampiran #$id',
      ),
      mimeType: _asNullableString(json['mime_type']),
      fileSizeBytes: _asNullableInt(json['file_size_bytes']),
      downloadPath: explicitUrl ?? '/medical-attachments/$id/download',
    );
  }

  final int id;
  final String fileName;
  final String? mimeType;
  final int? fileSizeBytes;
  final String downloadPath;

  bool get isImage =>
      mimeType != null && mimeType!.toLowerCase().startsWith('image/');

  String get formattedSize {
    if (fileSizeBytes == null) return '';
    if (fileSizeBytes! < 1024) return '$fileSizeBytes B';
    if (fileSizeBytes! < 1024 * 1024) {
      return '${(fileSizeBytes! / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSizeBytes! / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// Owner-safe electronic medical record (`MedicalRecordResource`).
/// Deliberately NEVER exposes clinician `internal_notes`.
class MedicalRecord {
  const MedicalRecord({
    required this.id,
    this.visitNumber = '',
    required this.date,
    required this.clinicName,
    required this.doctorName,
    required this.petName,
    this.petId,
    required this.diagnosis,
    this.differentialDiagnosis,
    required this.treatment,
    required this.complaint,
    this.nursingNotes,
    this.weightKg,
    this.temperatureC,
    this.heartRateBpm,
    this.respiratoryRateRpm,
    this.physicalExamNotes,
    this.procedures = const [],
    this.attachments = const [],
    required this.status,
  });

  factory MedicalRecord.fromJson(Map<String, dynamic> json) {
    final pet = _asMap(json['pet']);
    final clinic = _asMap(json['clinic']);
    final doctor = _asMap(json['doctor']);
    final visit = _asMap(json['visit']);
    final doctorUser = _asMap(doctor['user']);
    final procMaps = _asMapList(json['procedures']);
    final attachMaps = _asMapList(json['attachments']);

    final dateShort = _formatDateOnly(_asString(
      json['recorded_at'] ?? json['finalized_at'] ?? json['created_at'] ?? visit['checked_in_at'],
    ));

    return MedicalRecord(
      id: _asString(json['id']),
      visitNumber: _asString(visit['visit_number'] ?? json['visit_number']),
      date: dateShort,
      clinicName: _asString(clinic['name'], 'Klinik'),
      doctorName: _asString(
        doctorUser['name'] ?? doctor['name'],
        'Dokter Hewan',
      ),
      petName: _asString(pet['name'], 'Hewan'),
      petId: _asNullableInt(json['pet_id'] ?? pet['id']),
      diagnosis: _asString(json['primary_diagnosis'], '-'),
      differentialDiagnosis: _asNullableString(json['differential_diagnosis']),
      treatment: _asString(json['treatment_instructions'], '-'),
      complaint: _asString(json['chief_complaint'], '-'),
      nursingNotes: _asNullableString(json['nursing_notes']),
      weightKg: _asNullableDouble(json['weight_kg']),
      temperatureC: _asNullableDouble(json['temperature_c']),
      heartRateBpm: _asNullableInt(json['heart_rate_bpm']),
      respiratoryRateRpm: _asNullableInt(json['respiratory_rate_rpm']),
      physicalExamNotes: _asNullableString(json['physical_examination_notes']),
      procedures: procMaps
          .map((p) => _asString(p['procedure_name']))
          .where((n) => n.isNotEmpty)
          .toList(growable: false),
      attachments: attachMaps
          .map(MedicalAttachment.fromJson)
          .toList(growable: false),
      status: _asString(json['status'], 'final'),
    );
  }

  final String id;
  final String visitNumber;
  final String date;
  final String clinicName;
  final String doctorName;
  final String petName;
  final int? petId;
  final String diagnosis;
  final String? differentialDiagnosis;
  final String treatment;
  final String complaint;
  final String? nursingNotes;
  final double? weightKg;
  final double? temperatureC;
  final int? heartRateBpm;
  final int? respiratoryRateRpm;
  final String? physicalExamNotes;
  final List<String> procedures;
  final List<MedicalAttachment> attachments;
  final String status;

  int? get numericId => int.tryParse(id);
}

class Vaccine {
  const Vaccine({
    required this.id,
    required this.name,
    required this.petName,
    this.clinicName = '',
    required this.date,
    required this.nextDue,
    required this.status,
    this.batchNumber,
    this.notes,
  });

  factory Vaccine.fromJson(Map<String, dynamic> json) {
    final pet = _asMap(json['pet']);
    final clinic = _asMap(json['clinic']);
    final adminDate = _formatDateOnly(_asString(json['administered_date']));
    final nextDate = _formatDateOnly(_asString(json['next_due_date']));

    var statusLabel = 'Selesai';
    if (nextDate.isNotEmpty) {
      final parsedNext = DateTime.tryParse(nextDate);
      if (parsedNext != null) {
        final daysLeft = parsedNext.difference(DateTime.now()).inDays;
        if (daysLeft < 0) {
          statusLabel = 'Terlewat';
        } else if (daysLeft <= 14) {
          statusLabel = 'Segera Jatuh Tempo';
        } else {
          statusLabel = 'Aktif';
        }
      }
    }

    return Vaccine(
      id: _asString(json['id']),
      name: _asString(json['vaccine_name']),
      petName: _asString(pet['name'], 'Hewan'),
      clinicName: _asString(clinic['name']),
      date: adminDate,
      nextDue: nextDate.isEmpty ? '-' : nextDate,
      status: statusLabel,
      batchNumber: _asNullableString(json['batch_number']),
      notes: _asNullableString(json['notes']),
    );
  }

  final String id;
  final String name;
  final String petName;
  final String clinicName;
  final String date;
  final String nextDue;
  final String status;
  final String? batchNumber;
  final String? notes;
}

class Prescription {
  const Prescription({
    required this.id,
    required this.prescriptionNumber,
    required this.drugName,
    required this.petName,
    required this.clinicName,
    required this.doctorName,
    required this.dosage,
    required this.status,
    required this.issuedDate,
    this.items = const [],
  });

  factory Prescription.fromJson(Map<String, dynamic> json) {
    final pet = _asMap(json['pet']);
    final clinic = _asMap(json['clinic']);
    final doctor = _asMap(json['doctor']);
    final doctorUser = _asMap(doctor['user']);
    final itemMaps = _asMapList(json['items']);

    final names = itemMaps
        .map((i) => _asString(i['medicine_name']))
        .where((n) => n.isNotEmpty)
        .toList(growable: false);
    final dosages = itemMaps
        .map((i) {
          final med = _asString(i['medicine_name']);
          final dose = _asString(i['dosage_instruction']);
          final qty = _asInt(i['quantity_prescribed'], 0);
          return '$med ($dose${qty > 0 ? ', $qty unit' : ''})';
        })
        .where((s) => s.trim().isNotEmpty)
        .toList(growable: false);

    final createdRaw = _asString(json['created_at']);
    final createdDate =
        createdRaw.length >= 10 ? createdRaw.substring(0, 10) : createdRaw;

    return Prescription(
      id: _asString(json['id']),
      prescriptionNumber: _asString(json['prescription_number']),
      drugName: names.isNotEmpty
          ? names.join(', ')
          : _asString(json['prescription_number'], 'Resep'),
      petName: _asString(pet['name'], 'Hewan'),
      clinicName: _asString(clinic['name'], 'Klinik'),
      doctorName: _asString(doctorUser['name'], 'Dokter'),
      dosage: dosages.isNotEmpty ? dosages.join(' • ') : '-',
      status: _asString(json['status'], 'waiting'),
      issuedDate: createdDate,
      items: itemMaps
          .map(PrescriptionLineItem.fromJson)
          .toList(growable: false),
    );
  }

  final String id;
  final String prescriptionNumber;
  final String drugName;
  final String petName;
  final String clinicName;
  final String doctorName;
  final String dosage;
  final String status;
  final String issuedDate;
  final List<PrescriptionLineItem> items;

  String get statusLabel {
    switch (status) {
      case 'waiting':
      case 'pending':
        return 'Menunggu Apoteker';
      case 'processing':
      case 'preparing':
        return 'Sedang Disiapkan';
      case 'partial':
        return 'Diserahkan Sebagian';
      case 'completed':
      case 'dispensed':
        return 'Sudah Diserahkan';
      case 'rejected':
      case 'cancelled':
        return 'Ditolak/Dibatalkan';
      default:
        return status;
    }
  }
}

class PrescriptionLineItem {
  const PrescriptionLineItem({
    required this.medicineName,
    required this.dosageInstruction,
    this.usageNotes,
    required this.quantityPrescribed,
    required this.quantityDispensed,
  });

  factory PrescriptionLineItem.fromJson(Map<String, dynamic> json) {
    return PrescriptionLineItem(
      medicineName: _asString(json['medicine_name']),
      dosageInstruction: _asString(json['dosage_instruction']),
      usageNotes: _asNullableString(json['usage_notes']),
      quantityPrescribed: _asInt(json['quantity_prescribed']),
      quantityDispensed: _asInt(json['quantity_dispensed']),
    );
  }

  final String medicineName;
  final String dosageInstruction;
  final String? usageNotes;
  final int quantityPrescribed;
  final int quantityDispensed;
}

class FollowUp {
  const FollowUp({
    required this.id,
    required this.title,
    required this.petName,
    this.clinicName = '',
    required this.date,
    this.notes,
    required this.status,
  });

  factory FollowUp.fromJson(Map<String, dynamic> json) {
    final pet = _asMap(json['pet']);
    final clinic = _asMap(json['clinic']);
    final dateShort = _formatDateOnly(_asString(json['scheduled_date']));

    return FollowUp(
      id: _asString(json['id']),
      title: _asString(json['title'], 'Kontrol Ulang'),
      petName: _asString(pet['name'], 'Hewan'),
      clinicName: _asString(clinic['name']),
      date: dateShort,
      notes: _asNullableString(json['notes']),
      status: _asString(json['status'], 'scheduled'),
    );
  }

  final String id;
  final String title;
  final String petName;
  final String clinicName;
  final String date;
  final String? notes;
  final String status;

  String get statusLabel {
    switch (status) {
      case 'scheduled':
      case 'pending':
        return 'Terjadwal';
      case 'completed':
        return 'Selesai';
      case 'missed':
        return 'Terlewat';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }
}

class PaymentMethodModel {
  const PaymentMethodModel({
    required this.id,
    required this.code,
    required this.name,
    required this.isActive,
  });

  factory PaymentMethodModel.fromJson(Map<String, dynamic> json) {
    return PaymentMethodModel(
      id: _asInt(json['id']),
      code: _asString(json['code']),
      name: _asString(json['name']),
      isActive: _asBool(json['is_active'], true),
    );
  }

  final int id;
  final String code;
  final String name;
  final bool isActive;

  /// Only `qris` and `transfer` are accepted by `POST /owner/invoices/{id}/pay`.
  bool get isMobileSubmittable => code == 'qris' || code == 'transfer';
}

class InvoiceItemModel {
  const InvoiceItemModel({
    required this.description,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.itemType,
  });

  factory InvoiceItemModel.fromJson(Map<String, dynamic> json) {
    final qty = _asInt(json['quantity'], 1);
    final unit = _asDouble(json['unit_price']);
    final total = _asDouble(json['total_price'], unit * qty);
    return InvoiceItemModel(
      description: _asString(
        json['description'] ?? json['item_name'],
        'Item Layanan',
      ),
      quantity: qty,
      unitPrice: unit,
      totalPrice: total,
      itemType: _asNullableString(json['item_type']),
    );
  }

  final String description;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? itemType;
}

class PaymentRecordModel {
  const PaymentRecordModel({
    required this.id,
    required this.paymentNumber,
    required this.paymentMethodCode,
    required this.amount,
    required this.status,
    this.paidAt,
    this.approvalReference,
  });

  factory PaymentRecordModel.fromJson(Map<String, dynamic> json) {
    return PaymentRecordModel(
      id: _asInt(json['id']),
      paymentNumber: _asString(json['payment_number']),
      paymentMethodCode: _asString(json['payment_method_code']),
      amount: _asDouble(json['amount']),
      status: _asString(json['status'], 'pending'),
      paidAt: _asNullableString(json['paid_at'] ?? json['created_at']),
      approvalReference: _asNullableString(json['approval_reference']),
    );
  }

  final int id;
  final String paymentNumber;
  final String paymentMethodCode;
  final double amount;
  final String status;
  final String? paidAt;
  final String? approvalReference;

  String get statusLabel {
    switch (status) {
      case 'pending':
        return 'Menunggu Verifikasi Kasir';
      case 'completed':
        return 'Terverifikasi / Lunas';
      case 'rejected':
        return 'Ditolak';
      case 'refunded':
        return 'Dikembalikan';
      default:
        return status;
    }
  }
}

class PaymentInvoice {
  const PaymentInvoice({
    required this.id,
    required this.invoiceNumber,
    required this.clinicName,
    required this.petName,
    required this.date,
    required this.subtotalAmount,
    required this.discountAmount,
    required this.taxAmount,
    required this.totalAmount,
    required this.paidAmount,
    required this.remainingAmount,
    required this.status,
    required this.paymentStatus,
    this.items = const [],
    this.payments = const [],
  });

  factory PaymentInvoice.fromJson(Map<String, dynamic> json) {
    final clinic = _asMap(json['clinic']);
    final pet = _asMap(json['pet']);
    final created = _asString(json['issued_at'] ?? json['created_at']);
    final dateShort =
        created.length >= 10 ? created.substring(0, 10) : created;
    final total = _asDouble(json['total_amount']);
    final paid = _asDouble(json['paid_amount']);
    final remaining = json['remaining_amount'] != null
        ? _asDouble(json['remaining_amount'])
        : (total - paid).clamp(0.0, double.infinity);

    return PaymentInvoice(
      id: _asString(json['id']),
      invoiceNumber: _asString(json['invoice_number']),
      clinicName: _asString(clinic['name'], 'Klinik'),
      petName: _asString(pet['name'], 'Hewan'),
      date: dateShort,
      subtotalAmount: _asDouble(json['subtotal_amount'], total),
      discountAmount: _asDouble(json['discount_amount']),
      taxAmount: _asDouble(json['tax_amount']),
      totalAmount: total,
      paidAmount: paid,
      remainingAmount: remaining,
      status: _asString(json['status'], 'issued'),
      paymentStatus: _asString(json['payment_status'] ?? json['status'], 'unpaid'),
      items: _asMapList(json['items'])
          .map(InvoiceItemModel.fromJson)
          .toList(growable: false),
      payments: _asMapList(json['payments'])
          .map(PaymentRecordModel.fromJson)
          .toList(growable: false),
    );
  }

  final String id;
  final String invoiceNumber;
  final String clinicName;
  final String petName;
  final String date;
  final double subtotalAmount;
  final double discountAmount;
  final double taxAmount;
  final double totalAmount;
  final double paidAmount;
  final double remainingAmount;
  final String status;
  final String paymentStatus;
  final List<InvoiceItemModel> items;
  final List<PaymentRecordModel> payments;

  int? get numericId => int.tryParse(id);

  bool get hasPendingPayment =>
      payments.any((p) => p.status == 'pending');

  bool get isSettled =>
      paymentStatus == 'paid' || status == 'paid';

  bool get isVoidOrRefunded =>
      status == 'voided' ||
      status == 'refunded' ||
      paymentStatus == 'voided' ||
      paymentStatus == 'refunded';

  bool get canPay => !isSettled && !isVoidOrRefunded && remainingAmount > 0;

  String get formattedTotal => 'Rp ${_formatCurrency(totalAmount)}';
  String get formattedRemaining => 'Rp ${_formatCurrency(remainingAmount)}';

  String get statusLabel {
    if (isVoidOrRefunded) {
      return status == 'refunded' ? 'Dikembalikan' : 'Dibatalkan (Void)';
    }
    if (isSettled) return 'Lunas';
    if (hasPendingPayment) return 'Menunggu Verifikasi';
    if (paymentStatus == 'partial') return 'Dibayar Sebagian';
    return 'Belum Bayar';
  }
}

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.body,
    required this.time,
    required this.type,
    required this.isUnread,
    this.readAt,
  });

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    final readAt = _asNullableString(json['read_at']);
    final created = _asString(json['created_at']);
    final shortTime = created.length >= 16
        ? created.substring(0, 16).replaceFirst('T', ' ')
        : created;
    return NotificationItem(
      id: _asString(json['id']),
      title: _asString(json['title'], 'Notifikasi'),
      body: _asString(json['body'] ?? json['message']),
      time: shortTime,
      type: _asString(json['type'], 'info'),
      isUnread: readAt == null,
      readAt: readAt,
    );
  }

  final String id;
  final String title;
  final String body;
  final String time;
  final String type;
  final bool isUnread;
  final String? readAt;

  int? get numericId => int.tryParse(id);

  NotificationItem copyWith({bool? isUnread, String? readAt}) {
    return NotificationItem(
      id: id,
      title: title,
      body: body,
      time: time,
      type: type,
      isUnread: isUnread ?? this.isUnread,
      readAt: readAt ?? this.readAt,
    );
  }
}

class NotificationsPageData {
  const NotificationsPageData({
    required this.items,
    required this.unreadCount,
    required this.meta,
  });

  final List<NotificationItem> items;
  final int unreadCount;
  final PaginationMeta meta;
}

class AIMessage {
  const AIMessage({
    this.id,
    required this.text,
    required this.isUser,
    required this.time,
    this.safetyNotice,
  });

  factory AIMessage.fromJson(Map<String, dynamic> json) {
    final created = _asString(json['created_at']);
    final timeStr = created.length >= 16 ? created.substring(11, 16) : '';
    final role =
        _asString(json['sender'] ?? json['role'], 'assistant').trim().toLowerCase();
    return AIMessage(
      id: _asNullableInt(json['id']),
      text: _asString(json['content'] ?? json['message']),
      isUser: role == 'user',
      time: timeStr.isNotEmpty ? timeStr : 'Baru saja',
      safetyNotice: _asNullableString(json['safety_notice'] ?? json['disclaimer']),
    );
  }

  final int? id;
  final String text;
  final bool isUser;
  final String time;
  final String? safetyNotice;
}

class AiConversationModel {
  const AiConversationModel({
    required this.id,
    required this.title,
    this.petId,
    this.petName,
    this.usePetProfile = true,
    this.useMedicalHistory = true,
    required this.updatedAt,
    this.messages = const [],
  });

  factory AiConversationModel.fromJson(Map<String, dynamic> json) {
    final pet = _asMap(json['pet']);
    final updatedRaw = _asString(json['updated_at'] ?? json['created_at']);
    final updatedShort = updatedRaw.length >= 16
        ? updatedRaw.substring(0, 16).replaceFirst('T', ' ')
        : updatedRaw;
    return AiConversationModel(
      id: _asInt(json['id']),
      title: _asString(json['title'], 'Konsultasi AI'),
      petId: _asNullableInt(json['pet_id'] ?? pet['id']),
      petName: _asNullableString(pet['name']),
      usePetProfile: _asBool(json['use_pet_profile'], true),
      useMedicalHistory: _asBool(json['use_medical_history'], true),
      updatedAt: updatedShort,
      messages: _asMapList(json['messages'])
          .map(AIMessage.fromJson)
          .toList(growable: false),
    );
  }

  final int id;
  final String title;
  final int? petId;
  final String? petName;
  final bool usePetProfile;
  final bool useMedicalHistory;
  final String updatedAt;
  final List<AIMessage> messages;

  AiConversationModel copyWith({
    String? title,
    bool? usePetProfile,
    bool? useMedicalHistory,
    List<AIMessage>? messages,
  }) {
    return AiConversationModel(
      id: id,
      title: title ?? this.title,
      petId: petId,
      petName: petName,
      usePetProfile: usePetProfile ?? this.usePetProfile,
      useMedicalHistory: useMedicalHistory ?? this.useMedicalHistory,
      updatedAt: updatedAt,
      messages: messages ?? this.messages,
    );
  }
}

String _formatCurrency(double amount) {
  final intVal = amount.round();
  final digits = intVal.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final posFromRight = digits.length - i;
    buf.write(digits[i]);
    if (posFromRight > 1 && posFromRight % 3 == 1) {
      buf.write('.');
    }
  }
  return intVal < 0 ? '-${buf.toString()}' : buf.toString();
}

String _shortTime(String raw) {
  final trimmed = raw.trim();
  if (trimmed.length >= 5) return trimmed.substring(0, 5);
  return trimmed;
}
