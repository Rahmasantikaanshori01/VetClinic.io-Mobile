import 'dart:io';

import '../core/constants/app_constants.dart';
import '../core/network/api_client.dart';
import '../models/models.dart';

/// Abstraction for obtaining a device push token without coupling directly to
/// Firebase when `google-services.json` is not configured.
abstract interface class PushTokenProvider {
  Future<String?> getToken();
}

class NoopPushTokenProvider implements PushTokenProvider {
  @override
  Future<String?> getToken() async => null;
}

class EngagementRepository {
  EngagementRepository({
    required VetApiClient apiClient,
    PushTokenProvider? pushTokenProvider,
  })  : _api = apiClient,
        _pushTokenProvider = pushTokenProvider ?? NoopPushTokenProvider();

  final VetApiClient _api;
  final PushTokenProvider _pushTokenProvider;
  String? _registeredDeviceToken;

  String? get registeredDeviceToken => _registeredDeviceToken;

  Future<NotificationsPageData> fetchNotifications({
    int page = 1,
    int perPage = 30,
  }) async {
    final res = await _api.getJson(
      '/notifications',
      query: {'page': page, 'per_page': perPage},
    );
    final data = res['data'];
    List<dynamic> rawItems = const [];
    int unread = 0;

    if (data is Map) {
      final list = data['notifications'];
      if (list is List) rawItems = list;
      unread = (data['unread_count'] is num)
          ? (data['unread_count'] as num).toInt()
          : int.tryParse(data['unread_count']?.toString() ?? '') ?? 0;
    } else if (data is List) {
      rawItems = data;
    }

    final items = rawItems
        .whereType<Map>()
        .map((m) =>
            NotificationItem.fromJson(m.map((k, v) => MapEntry(k.toString(), v))))
        .toList(growable: false);

    if (unread == 0 && items.isNotEmpty) {
      unread = items.where((n) => n.isUnread).length;
    }

    final meta = PaginationMeta.fromJson(
      res['meta'] is Map<String, dynamic>
          ? res['meta'] as Map<String, dynamic>
          : null,
    );
    return NotificationsPageData(items: items, unreadCount: unread, meta: meta);
  }

  Future<void> markNotificationRead(int id) async {
    await _api.postJson('/notifications/$id/read');
  }

  Future<void> markAllNotificationsRead() async {
    await _api.postJson('/notifications/read-all');
  }

  /// Registers a push token with Laravel if [explicitToken] is given or if
  /// `ENABLE_FCM=true` and a native provider returns a token.
  Future<bool> syncDeviceToken({String? explicitToken}) async {
    if (!AppConstants.enableFcmPush && explicitToken == null) {
      return false;
    }
    final token = explicitToken ?? await _pushTokenProvider.getToken();
    if (token == null || token.trim().isEmpty) return false;

    final platform = Platform.isIOS ? 'ios' : 'android';
    await _api.postJson(
      '/notifications/device-tokens',
      body: {
        'token': token.trim(),
        'platform': platform,
        'device_name': 'vetclinic-mobile-$platform',
      },
    );
    _registeredDeviceToken = token.trim();
    return true;
  }

  Future<void> unregisterDeviceToken({String? explicitToken}) async {
    final token = explicitToken ?? _registeredDeviceToken;
    if (token == null || token.isEmpty) return;
    try {
      await _api.deleteJson(
        '/notifications/device-tokens',
        body: {'token': token},
      );
    } finally {
      _registeredDeviceToken = null;
    }
  }

  // ---- Tanya AI ----

  Future<List<AiConversationModel>> fetchAiConversations() async {
    final res = await _api.getJson('/owner/ai/conversations');
    final raw = res['data'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((m) =>
            AiConversationModel.fromJson(m.map((k, v) => MapEntry(k.toString(), v))))
        .toList(growable: false);
  }

  Future<AiConversationModel> fetchAiConversationDetail(int conversationId) async {
    final res = await _api.getJson('/owner/ai/conversations/$conversationId');
    final data = res['data'];
    return AiConversationModel.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  Future<AiConversationModel> sendAiChat({
    int? conversationId,
    int? petId,
    required String message,
    bool? usePetProfile,
    bool? useMedicalHistory,
  }) async {
    final res = await _api.postJson(
      '/owner/ai/chat',
      body: {
        if (conversationId != null) 'conversation_id': conversationId,
        if (petId != null) 'pet_id': petId,
        'message': message.trim(),
        if (usePetProfile != null) 'use_pet_profile': usePetProfile,
        if (useMedicalHistory != null) 'use_medical_history': useMedicalHistory,
      },
    );
    final data = res['data'];
    final map = data is Map<String, dynamic> ? data : <String, dynamic>{};
    if (map['conversation'] is Map) {
      final convMap =
          (map['conversation'] as Map).map((k, v) => MapEntry(k.toString(), v));
      final base = AiConversationModel.fromJson(convMap);
      final parsedMessages = <AIMessage>[...base.messages];
      if (map['user_message'] is Map) {
        parsedMessages.add(AIMessage.fromJson(
          (map['user_message'] as Map).map((k, v) => MapEntry(k.toString(), v)),
        ));
      }
      if (map['assistant_message'] is Map) {
        parsedMessages.add(AIMessage.fromJson(
          (map['assistant_message'] as Map)
              .map((k, v) => MapEntry(k.toString(), v)),
        ));
      }
      if (parsedMessages.isNotEmpty) {
        return base.copyWith(messages: parsedMessages);
      }
      return fetchAiConversationDetail(base.id);
    }
    return AiConversationModel.fromJson(map);
  }

  Future<AiConversationModel> updateAiConsent(
    int conversationId, {
    bool? usePetProfile,
    bool? useMedicalHistory,
  }) async {
    final res = await _api.patchJson(
      '/owner/ai/conversations/$conversationId/consent',
      body: {
        if (usePetProfile != null) 'use_pet_profile': usePetProfile,
        if (useMedicalHistory != null) 'use_medical_history': useMedicalHistory,
      },
    );
    final data = res['data'];
    return AiConversationModel.fromJson(
      data is Map<String, dynamic> ? data : <String, dynamic>{},
    );
  }

  Future<void> deleteAiConversation(int conversationId) async {
    await _api.deleteJson('/owner/ai/conversations/$conversationId');
  }

  Future<void> clearAllAiConversations() async {
    await _api.deleteJson('/owner/ai/conversations');
  }
}

