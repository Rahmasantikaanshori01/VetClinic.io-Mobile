import '../core/network/api_client.dart';
import '../models/models.dart';

class ClinicBookingRepository {
  ClinicBookingRepository({required VetApiClient apiClient}) : _api = apiClient;

  final VetApiClient _api;

  Future<PaginatedResult<Clinic>> fetchClinics({
    String? search,
    bool? vaccinationOnly,
    int page = 1,
    int perPage = 20,
    CancelToken? cancelToken,
  }) async {
    final res = await _api.getJson(
      '/clinics',
      auth: false,
      cancelToken: cancelToken,
      query: {
        'page': page,
        'per_page': perPage,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (vaccinationOnly == true) 'vaccination': '1',
      },
    );
    final raw = res['data'];
    final items = raw is List
        ? raw
            .whereType<Map>()
            .map((m) => Clinic.fromJson(m.map((k, v) => MapEntry(k.toString(), v))))
            .toList(growable: false)
        : const <Clinic>[];
    final meta = PaginationMeta.fromJson(
      res['meta'] is Map<String, dynamic>
          ? res['meta'] as Map<String, dynamic>
          : null,
    );
    return PaginatedResult(items: items, meta: meta);
  }

  Future<Clinic> fetchClinicDetail(int clinicId, {CancelToken? cancelToken}) async {
    final res = await _api.getJson(
      '/clinics/$clinicId',
      auth: false,
      cancelToken: cancelToken,
    );
    final data = res['data'];
    return Clinic.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  Future<ClinicAvailability> fetchAvailability({
    required int clinicId,
    required String date,
    int? doctorClinicUserId,
    CancelToken? cancelToken,
  }) async {
    final res = await _api.getJson(
      '/clinics/$clinicId/availability',
      auth: false,
      cancelToken: cancelToken,
      query: {
        'date': date,
        if (doctorClinicUserId != null)
          'doctor_clinic_user_id': doctorClinicUserId,
      },
    );
    final data = res['data'];
    return ClinicAvailability.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  Future<PaginatedResult<Booking>> fetchAppointments({
    int page = 1,
    int perPage = 20,
    String? status,
  }) async {
    final res = await _api.getJson(
      '/owner/appointments',
      query: {
        'page': page,
        'per_page': perPage,
        if (status != null && status.isNotEmpty) 'status': status,
      },
    );
    final raw = res['data'];
    final items = raw is List
        ? raw
            .whereType<Map>()
            .map((m) => Booking.fromJson(m.map((k, v) => MapEntry(k.toString(), v))))
            .toList(growable: false)
        : const <Booking>[];
    final meta = PaginationMeta.fromJson(
      res['meta'] is Map<String, dynamic>
          ? res['meta'] as Map<String, dynamic>
          : null,
    );
    return PaginatedResult(items: items, meta: meta);
  }

  Future<Booking> fetchAppointmentDetail(int appointmentId) async {
    final res = await _api.getJson('/owner/appointments/$appointmentId');
    final data = res['data'];
    return Booking.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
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
    final res = await _api.postJson(
      '/owner/appointments',
      body: {
        'clinic_id': clinicId,
        'pet_id': petId,
        'clinic_service_id': clinicServiceId,
        if (doctorClinicUserId != null)
          'doctor_clinic_user_id': doctorClinicUserId,
        'appointment_date': appointmentDate,
        'appointment_time': appointmentTime,
        'complaint': complaint.trim(),
        if (notes != null && notes.trim().isNotEmpty) 'notes': notes.trim(),
        'consent_medical_access': consentMedicalAccess,
      },
    );
    final data = res['data'];
    return Booking.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  Future<Booking> cancelAppointment(int appointmentId, {String? reason}) async {
    final res = await _api.postJson(
      '/owner/appointments/$appointmentId/cancel',
      body: {
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
    );
    final data = res['data'];
    return Booking.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  Future<Booking> rescheduleAppointment(
    int appointmentId, {
    required String appointmentDate,
    required String appointmentTime,
  }) async {
    final res = await _api.postJson(
      '/owner/appointments/$appointmentId/reschedule',
      body: {
        'appointment_date': appointmentDate,
        'appointment_time': appointmentTime,
      },
    );
    final data = res['data'];
    return Booking.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  Future<LiveQueueState?> fetchLiveQueue({int? myOwnerId}) async {
    final res = await _api.getJson('/owner/queue/live');
    final data = res['data'];
    if (data == null || data is! Map) return null;
    return LiveQueueState.fromJson(
      data.map((k, v) => MapEntry(k.toString(), v)),
      myOwnerId: myOwnerId,
    );
  }
}

