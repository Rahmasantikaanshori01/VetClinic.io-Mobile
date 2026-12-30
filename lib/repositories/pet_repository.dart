import '../core/network/api_client.dart';
import '../models/models.dart';

class PetRepository {
  PetRepository({required VetApiClient apiClient}) : _api = apiClient;

  final VetApiClient _api;

  Future<PetTaxonomy> fetchTaxonomy() async {
    final res = await _api.getJson('/taxonomy/pets');
    final data = res['data'];
    return PetTaxonomy.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  Future<List<Pet>> fetchPets() async {
    final res = await _api.getJson('/owner/pets');
    final rawList = res['data'];
    if (rawList is! List) return const [];
    return rawList
        .whereType<Map>()
        .map(
          (e) => Pet.fromJson(
            e.map((k, v) => MapEntry(k.toString(), v)),
            resolveMediaUrl: _api.resolveMediaUrl,
          ),
        )
        .toList(growable: false);
  }

  Future<Pet> fetchPetDetail(int petId) async {
    final res = await _api.getJson('/owner/pets/$petId');
    final data = res['data'];
    return Pet.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
      resolveMediaUrl: _api.resolveMediaUrl,
    );
  }

  Future<Pet> createPet({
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
    if (photoFile != null) {
      final fields = <String, String>{
        'name': name.trim(),
        'species_name': speciesName.trim(),
        if (breedName != null && breedName.trim().isNotEmpty)
          'breed_name': breedName.trim(),
        if (sex != null && sex.trim().isNotEmpty) 'sex': sex.trim(),
        if (birthDate != null && birthDate.trim().isNotEmpty)
          'birth_date': birthDate.trim(),
        if (weightKg != null) 'weight_kg': weightKg.toString(),
        if (conditionStatus != null && conditionStatus.trim().isNotEmpty)
          'condition_status': conditionStatus.trim(),
        if (microchipNumber != null && microchipNumber.trim().isNotEmpty)
          'microchip_number': microchipNumber.trim(),
        if (allergiesNotes != null && allergiesNotes.trim().isNotEmpty)
          'allergies_notes': allergiesNotes.trim(),
        if (specialNotes != null && specialNotes.trim().isNotEmpty)
          'special_notes': specialNotes.trim(),
      };
      final res = await _api.sendMultipart(
        '/owner/pets',
        fields: fields,
        files: [photoFile],
      );
      return Pet.fromJson(
        _mapData(res['data']),
        resolveMediaUrl: _api.resolveMediaUrl,
      );
    }

    final res = await _api.postJson(
      '/owner/pets',
      body: {
        'name': name.trim(),
        'species_name': speciesName.trim(),
        if (breedName != null && breedName.trim().isNotEmpty)
          'breed_name': breedName.trim(),
        if (sex != null && sex.trim().isNotEmpty) 'sex': sex.trim(),
        if (birthDate != null && birthDate.trim().isNotEmpty)
          'birth_date': birthDate.trim(),
        if (weightKg != null) 'weight_kg': weightKg,
        if (conditionStatus != null && conditionStatus.trim().isNotEmpty)
          'condition_status': conditionStatus.trim(),
        if (microchipNumber != null && microchipNumber.trim().isNotEmpty)
          'microchip_number': microchipNumber.trim(),
        if (allergiesNotes != null && allergiesNotes.trim().isNotEmpty)
          'allergies_notes': allergiesNotes.trim(),
        if (specialNotes != null && specialNotes.trim().isNotEmpty)
          'special_notes': specialNotes.trim(),
      },
    );
    return Pet.fromJson(
      _mapData(res['data']),
      resolveMediaUrl: _api.resolveMediaUrl,
    );
  }

  Future<Pet> updatePet(
    int petId, {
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
    if (photoFile != null) {
      final fields = <String, String>{
        'name': name.trim(),
        'species_name': speciesName.trim(),
        if (breedName != null) 'breed_name': breedName.trim(),
        if (sex != null) 'sex': sex.trim(),
        if (birthDate != null && birthDate.trim().isNotEmpty)
          'birth_date': birthDate.trim(),
        if (weightKg != null) 'weight_kg': weightKg.toString(),
        if (conditionStatus != null)
          'condition_status': conditionStatus.trim(),
        if (microchipNumber != null) 'microchip_number': microchipNumber.trim(),
        if (allergiesNotes != null) 'allergies_notes': allergiesNotes.trim(),
        if (specialNotes != null) 'special_notes': specialNotes.trim(),
      };
      final res = await _api.sendMultipart(
        '/owner/pets/$petId',
        overrideMethod: 'PUT',
        fields: fields,
        files: [photoFile],
      );
      return Pet.fromJson(
        _mapData(res['data']),
        resolveMediaUrl: _api.resolveMediaUrl,
      );
    }

    final res = await _api.putJson(
      '/owner/pets/$petId',
      body: {
        'name': name.trim(),
        'species_name': speciesName.trim(),
        if (breedName != null) 'breed_name': breedName.trim(),
        if (sex != null) 'sex': sex.trim(),
        if (birthDate != null && birthDate.trim().isNotEmpty)
          'birth_date': birthDate.trim(),
        if (weightKg != null) 'weight_kg': weightKg,
        if (conditionStatus != null)
          'condition_status': conditionStatus.trim(),
        if (microchipNumber != null) 'microchip_number': microchipNumber.trim(),
        if (allergiesNotes != null) 'allergies_notes': allergiesNotes.trim(),
        if (specialNotes != null) 'special_notes': specialNotes.trim(),
      },
    );
    return Pet.fromJson(
      _mapData(res['data']),
      resolveMediaUrl: _api.resolveMediaUrl,
    );
  }

  Future<void> deletePet(int petId) async {
    await _api.deleteJson('/owner/pets/$petId');
  }

  Future<void> updateClinicConsent({
    required int petId,
    required int clinicId,
    required bool shareMedicalRecords,
  }) async {
    await _api.postJson(
      '/owner/pets/$petId/consents',
      body: {
        'clinic_id': clinicId,
        'share_medical_records': shareMedicalRecords,
      },
    );
  }

  Map<String, dynamic> _mapData(dynamic raw) {
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) {
      return raw.map((k, v) => MapEntry(k.toString(), v));
    }
    return {};
  }
}

