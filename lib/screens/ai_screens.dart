import 'package:flutter/material.dart';

import '../core/network/api_client.dart';
import '../core/theme/theme_provider.dart';
import '../models/models.dart';
import '../state/app_controller.dart';
import '../widgets/custom_header.dart';

class AIChatScreen extends StatefulWidget {
  const AIChatScreen({super.key, required this.onNavigate});

  final ValueChanged<String> onNavigate;

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  int? _selectedPetId;
  bool _sending = false;
  bool _initDone = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initDone) {
      _initDone = true;
      final app = AppStateScope.of(context);
      _selectedPetId = app.selectedPet?.numericId ??
          (app.pets.isNotEmpty ? app.pets.first.numericId : null);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        app.refreshAiConversations();
      });
    }
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _inputCtrl.text).trim();
    if (text.isEmpty || _sending) return;
    if (preset == null) _inputCtrl.clear();

    setState(() => _sending = true);
    final app = AppStateScope.of(context);
    final privacy = app.currentUser?.preferences.privacy;

    try {
      await app.sendAiMessage(
        conversationId: app.activeAiConversation?.id,
        petId: app.activeAiConversation?.petId ?? _selectedPetId,
        message: text,
        usePetProfile:
            app.activeAiConversation?.usePetProfile ?? (privacy?.aiContext ?? true),
        useMedicalHistory: app.activeAiConversation?.useMedicalHistory ??
            (privacy?.shareMedicalRecords ?? true),
      );
      if (mounted && _scrollCtrl.hasClients) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
        if (_scrollCtrl.hasClients) {
          _scrollCtrl.animateTo(
            _scrollCtrl.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.displayMessage)));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final conv = app.activeAiConversation;
    final messages = conv?.messages ?? const <AIMessage>[];

    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Tanya AI Veteriner',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: palette.ink,
                        ),
                      ),
                      Text(
                        conv?.petName != null
                            ? 'Konteks: ${conv!.petName}'
                            : 'Konsultasi perawatan awal hewan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: palette.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Row(
                  children: [
                    CircleIconButton(
                      icon: Icons.add_comment_outlined,
                      onPressed: () {
                        setState(() => app.activeAiConversation = null);
                      },
                    ),
                    const SizedBox(width: 6),
                    CircleIconButton(
                      icon: Icons.history_rounded,
                      onPressed: () => widget.onNavigate('ai-history'),
                    ),
                    const SizedBox(width: 6),
                    CircleIconButton(
                      icon: Icons.tune_rounded,
                      onPressed: () => widget.onNavigate('ai-settings'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (app.pets.isNotEmpty && conv == null)
            SizedBox(
              height: 40,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                children: app.pets.map((p) {
                  final active = _selectedPetId == p.numericId;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('${p.emoji} ${p.name}'),
                      selected: active,
                      onSelected: (_) =>
                          setState(() => _selectedPetId = p.numericId),
                    ),
                  );
                }).toList(),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: palette.lavender.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Tanya AI memberikan informasi edukasi perawatan awal dan bukan pengganti diagnosis dokter hewan.',
                style: TextStyle(fontSize: 11, color: palette.ink),
              ),
            ),
          ),
          Expanded(
            child: messages.isEmpty
                ? SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mulai Pertanyaan Cepat',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: palette.ink,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...[
                          'Jadwal vaksinasi rutin apa yang direkomendasikan?',
                          'Apa tanda bahaya jika kucing tidak mau makan 24 jam?',
                          'Persiapan sebelum membawa hewan kontrol ke klinik?',
                        ].map(
                          (q) => GestureDetector(
                            onTap: () => _send(q),
                            child: Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: palette.surface,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                q,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: palette.ink,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    itemCount: messages.length,
                    itemBuilder: (_, idx) {
                      final m = messages[idx];
                      return Align(
                        alignment: m.isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.78,
                          ),
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: m.isUser ? palette.primary : palette.surface,
                            border: m.isUser
                                ? null
                                : Border.all(
                                    color: palette.muted.withValues(alpha: 0.14),
                                  ),
                            borderRadius: BorderRadius.only(
                              topLeft: const Radius.circular(18),
                              topRight: const Radius.circular(18),
                              bottomLeft: Radius.circular(m.isUser ? 18 : 6),
                              bottomRight: Radius.circular(m.isUser ? 6 : 18),
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.text,
                                textAlign: TextAlign.left,
                                softWrap: true,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  height: 1.4,
                                  color: m.isUser ? Colors.white : palette.ink,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                m.time,
                                textAlign: TextAlign.left,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: m.isUser
                                      ? Colors.white.withValues(alpha: 0.78)
                                      : palette.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 94),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputCtrl,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    decoration: InputDecoration(
                      hintText: 'Tulis pertanyaan seputar anabul...',
                      hintStyle: TextStyle(color: palette.muted, fontSize: 13),
                      filled: true,
                      fillColor: palette.surface2,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _sending ? null : () => _send(),
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: palette.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: _sending
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send_rounded,
                            color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AIHistoryScreen extends StatelessWidget {
  const AIHistoryScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(
                title: 'Riwayat Konsultasi AI',
                onBack: onBack,
                action: app.aiConversations.isNotEmpty
                    ? TextButton(
                        onPressed: () async {
                          await app.clearAllAiConversations();
                        },
                        child: const Text('Hapus Semua'),
                      )
                    : null,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: app.aiConversations.isEmpty
                    ? Center(
                        child: Text(
                          'Belum ada riwayat percakapan Tanya AI.',
                          style: TextStyle(color: palette.muted),
                        ),
                      )
                    : ListView.builder(
                        itemCount: app.aiConversations.length,
                        itemBuilder: (_, idx) {
                          final c = app.aiConversations[idx];
                          return Dismissible(
                            key: ValueKey(c.id),
                            direction: DismissDirection.endToStart,
                            onDismissed: (_) => app.deleteAiConversation(c.id),
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 16),
                              color: Colors.red.shade400,
                              child: const Icon(Icons.delete_outline,
                                  color: Colors.white),
                            ),
                            child: GestureDetector(
                              onTap: () async {
                                await app.openAiConversation(c.id);
                                if (context.mounted) onBack();
                              },
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: palette.surface,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            c.title,
                                            style: TextStyle(
                                              fontWeight: FontWeight.w800,
                                              color: palette.ink,
                                            ),
                                          ),
                                          Text(
                                            '${c.petName ?? 'Umum'} • ${c.updatedAt}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: palette.muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(Icons.chevron_right_rounded,
                                        color: palette.muted),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AISettingsScreen extends StatefulWidget {
  const AISettingsScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<AISettingsScreen> createState() => _AISettingsScreenState();
}

class _AISettingsScreenState extends State<AISettingsScreen> {
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final conv = app.activeAiConversation;
    final privacy = app.currentUser?.preferences.privacy;
    final useProfile = conv?.usePetProfile ?? (privacy?.aiContext ?? true);
    final useMedical =
        conv?.useMedicalHistory ?? (privacy?.shareMedicalRecords ?? true);

    Future<void> updateSettings({bool? nextProfile, bool? nextMedical}) async {
      setState(() => _saving = true);
      try {
        if (conv != null) {
          await app.updateAiConsent(
            conv.id,
            usePetProfile: nextProfile,
            useMedicalHistory: nextMedical,
          );
        }
        if (app.currentUser != null) {
          final prefs = app.currentUser!.preferences;
          await app.updateProfile(
            preferences: prefs.copyWith(
              privacy: prefs.privacy.copyWith(
                aiContext: nextProfile ?? prefs.privacy.aiContext,
                shareMedicalRecords:
                    nextMedical ?? prefs.privacy.shareMedicalRecords,
              ),
            ),
          );
        }
      } on ApiException catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(e.displayMessage)));
        }
      } finally {
        if (mounted) setState(() => _saving = false);
      }
    }

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(title: 'Konteks & Privasi AI', onBack: widget.onBack),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Gunakan Profil Hewan'),
                      subtitle: const Text(
                          'Sertakan spesies, usia, berat, dan alergi dalam jawaban AI'),
                      value: useProfile,
                      onChanged: _saving
                          ? null
                          : (v) => updateSettings(nextProfile: v),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Gunakan Ringkasan Riwayat Medis'),
                      subtitle: const Text(
                          'Izinkan AI membaca riwayat diagnosis non-rahasia'),
                      value: useMedical,
                      onChanged: _saving
                          ? null
                          : (v) => updateSettings(nextMedical: v),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
