import 'dart:typed_data';

import '../core/network/api_client.dart';
import '../models/models.dart';

class HealthRepository {
  HealthRepository({required VetApiClient apiClient}) : _api = apiClient;

  final VetApiClient _api;

  Future<PaginatedResult<VisitHistoryItem>> fetchVisitHistory({
    int? petId,
    int page = 1,
    int perPage = 20,
  }) async {
    final res = await _api.getJson(
      '/owner/visits',
      query: {
        'page': page,
        'per_page': perPage,
        if (petId != null) 'pet_id': petId,
      },
    );
    final raw = res['data'];
    final items = raw is List
        ? raw
            .whereType<Map>()
            .map((m) => VisitHistoryItem.fromJson(
                m.map((k, v) => MapEntry(k.toString(), v))))
            .toList(growable: false)
        : const <VisitHistoryItem>[];
    final meta = PaginationMeta.fromJson(
      res['meta'] is Map<String, dynamic>
          ? res['meta'] as Map<String, dynamic>
          : null,
    );
    return PaginatedResult(items: items, meta: meta);
  }

  Future<PaginatedResult<MedicalRecord>> fetchMedicalRecords({
    int? petId,
    int page = 1,
    int perPage = 20,
  }) async {
    final res = await _api.getJson(
      '/owner/medical-records',
      query: {
        'page': page,
        'per_page': perPage,
        if (petId != null) 'pet_id': petId,
      },
    );
    final raw = res['data'];
    final items = raw is List
        ? raw
            .whereType<Map>()
            .map((m) =>
                MedicalRecord.fromJson(m.map((k, v) => MapEntry(k.toString(), v))))
            .toList(growable: false)
        : const <MedicalRecord>[];
    final meta = PaginationMeta.fromJson(
      res['meta'] is Map<String, dynamic>
          ? res['meta'] as Map<String, dynamic>
          : null,
    );
    return PaginatedResult(items: items, meta: meta);
  }

  Future<MedicalRecord> fetchMedicalRecordDetail(int recordId) async {
    final res = await _api.getJson('/owner/medical-records/$recordId');
    final data = res['data'];
    return MedicalRecord.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  Future<List<MedicalAttachment>> fetchAttachments(int recordId) async {
    final res =
        await _api.getJson('/owner/medical-records/$recordId/attachments');
    final raw = res['data'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((m) =>
            MedicalAttachment.fromJson(m.map((k, v) => MapEntry(k.toString(), v))))
        .toList(growable: false);
  }

  Future<Uint8List> downloadAttachmentBytes(MedicalAttachment attachment) {
    final path = attachment.downloadPath.startsWith('http')
        ? attachment.downloadPath
        : '/medical-attachments/${attachment.id}/download';
    return _api.getBytes(path);
  }

  Future<List<Vaccine>> fetchVaccinations({int? petId}) async {
    final res = await _api.getJson(
      '/owner/vaccinations',
      query: {
        if (petId != null) 'pet_id': petId,
      },
    );
    final raw = res['data'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((m) => Vaccine.fromJson(m.map((k, v) => MapEntry(k.toString(), v))))
        .toList(growable: false);
  }

  Future<List<FollowUp>> fetchFollowUps({int? petId}) async {
    final res = await _api.getJson(
      '/owner/follow-ups',
      query: {
        if (petId != null) 'pet_id': petId,
      },
    );
    final raw = res['data'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map(
            (m) => FollowUp.fromJson(m.map((k, v) => MapEntry(k.toString(), v))))
        .toList(growable: false);
  }

  Future<PaginatedResult<Prescription>> fetchPrescriptions({
    int page = 1,
    int perPage = 20,
  }) async {
    final res = await _api.getJson(
      '/owner/prescriptions',
      query: {'page': page, 'per_page': perPage},
    );
    final raw = res['data'];
    final items = raw is List
        ? raw
            .whereType<Map>()
            .map((m) =>
                Prescription.fromJson(m.map((k, v) => MapEntry(k.toString(), v))))
            .toList(growable: false)
        : const <Prescription>[];
    final meta = PaginationMeta.fromJson(
      res['meta'] is Map<String, dynamic>
          ? res['meta'] as Map<String, dynamic>
          : null,
    );
    return PaginatedResult(items: items, meta: meta);
  }

  Future<Prescription> fetchPrescriptionDetail(int prescriptionId) async {
    final res = await _api.getJson('/owner/prescriptions/$prescriptionId');
    final data = res['data'];
    return Prescription.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }
}

