import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/theme_provider.dart';
import '../core/icons/vet_icons.dart';
import '../models/models.dart';
import '../widgets/custom_header.dart';

class AIChatScreen extends StatefulWidget {
  final Function(String screen) onNavigate;

  const AIChatScreen({super.key, required this.onNavigate});

  @override
  State<AIChatScreen> createState() => _AIChatScreenState();
}

class _AIChatScreenState extends State<AIChatScreen> {
  final List<AIMessage> _messages = [];
  final _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isTyping = false;

  final List<String> _suggestions = [
    'Bagaimana menjaga kesehatan kucing?',
    'Persiapan sebelum ke klinik',
    'Jadwal vaksin yang umum',
  ];

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage([String? textToSend]) {
    final text = textToSend ?? _inputController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(AIMessage(content: text, isUser: true, timestamp: 'Sekarang'));
      _inputController.clear();
      _isTyping = true;
    });

    _scrollToBottom();

    // Simulate AI response
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        setState(() {
          _isTyping = false;
          _messages.add(
            const AIMessage(
              content:
                  'Untuk menjaga kesehatan Mochi, pastikan pemberian nutrisi seimbang sesuai usianya, sediakan air bersih setiap saat, dan jadwalkan vaksinasi tahunan tepat waktu. Jika Mochi menunjukkan perubahan perilaku atau tanda-tanda sakit, segera buat jadwal periksa ke dokter hewan.',
              isUser: false,
              timestamp: 'Sekarang',
            ),
          );
        });
        _scrollToBottom();
      }
    });
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(
              title: 'Tanya AI',
              onBack: () => widget.onNavigate('home'),
              action: IconButton(
                icon: VetIcon(name: VetIconName.history, size: 20, color: palette.primary),
                onPressed: () => widget.onNavigate('aiHistory'),
              ),
            ),
            // Pet Context Strip
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: palette.muted.withValues(alpha: 0.16)),
              ),
              child: Row(
                children: [
                  Image.asset(AppConstants.mascotPath, width: 34, height: 34, fit: BoxFit.contain),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Konteks hewan', style: TextStyle(fontSize: 10.5, color: palette.muted)),
                      Text('Mochi (Kucing Persia)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: palette.ink)),
                    ],
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Konteks hewan disesuaikan ke Mochi')),
                      );
                    },
                    child: Text('Ganti', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: palette.primary)),
                  ),
                  IconButton(
                    icon: VetIcon(name: VetIconName.settings, size: 18, color: palette.muted),
                    onPressed: () => widget.onNavigate('aiSettings'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),

            // Chat Body
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                children: [
                  // Initial AI greeting
                  _buildAIBubble(
                    palette: palette,
                    text:
                        'Halo, Rahma! Aku asisten AI VetClinic.io. Aku bisa membantu informasi umum seputar nutrisi, kebersihan, perilaku, dan persiapan kunjungan Mochi.',
                  ),
                  const SizedBox(height: 12),
                  // Disclaimer
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: palette.surface2,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        VetIcon(name: VetIconName.shield, size: 16, color: palette.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Informasi AI bersifat edukasi umum dan bukan pengganti diagnosis medis dokter hewan.',
                            style: TextStyle(fontSize: 11.5, color: palette.ink, height: 1.3),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Suggestions if no messages
                  if (_messages.isEmpty) ...[
                    Text(
                      'Mungkin kamu ingin bertanya:',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: palette.muted),
                    ),
                    const SizedBox(height: 8),
                    ..._suggestions.map((s) => GestureDetector(
                          onTap: () => _sendMessage(s),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: palette.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: palette.muted.withValues(alpha: 0.16)),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    s,
                                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: palette.ink),
                                  ),
                                ),
                                VetIcon(name: VetIconName.arrow, size: 14, color: palette.primary),
                              ],
                            ),
                          ),
                        )),
                  ],

                  // Messages list
                  ..._messages.map((m) {
                    if (m.isUser) {
                      return _buildUserBubble(palette: palette, text: m.content);
                    } else {
                      return _buildAIBubble(palette: palette, text: m.content);
                    }
                  }),

                  if (_isTyping)
                    Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: palette.surface,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: palette.primary),
                                ),
                                const SizedBox(width: 8),
                                Text('VetBot sedang mengetik...', style: TextStyle(fontSize: 12, color: palette.muted)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            // Input Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: palette.surface,
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, -3)),
                ],
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: VetIcon(name: VetIconName.plus, size: 20, color: palette.muted),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Lampiran foto/catatan dipilih')),
                      );
                    },
                  ),
                  Expanded(
                    child: TextField(
                      controller: _inputController,
                      onSubmitted: (_) => _sendMessage(),
                      style: TextStyle(fontSize: 14, color: palette.ink),
                      decoration: InputDecoration(
                        hintText: 'Ketik pertanyaan seputar hewan...',
                        hintStyle: TextStyle(fontSize: 13, color: palette.muted.withValues(alpha: 0.7)),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: palette.primary,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const VetIcon(name: VetIconName.send, size: 16, color: Colors.white),
                      onPressed: () => _sendMessage(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAIBubble({required VetThemePalette palette, required String text}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12, right: 36),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(6),
          topRight: Radius.circular(18),
          bottomLeft: Radius.circular(18),
          bottomRight: Radius.circular(18),
        ),
        border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: palette.primary.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: VetIcon(name: VetIconName.spark, size: 16, color: palette.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 13.5, color: palette.ink, height: 1.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserBubble({required VetThemePalette palette, required String text}) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12, left: 40),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: palette.primary,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(6),
            bottomLeft: Radius.circular(18),
            bottomRight: Radius.circular(18),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 13.5, color: Colors.white, height: 1.4),
        ),
      ),
    );
  }
}

class AIHistoryScreen extends StatefulWidget {
  final Function(String screen) onNavigate;

  const AIHistoryScreen({super.key, required this.onNavigate});

  @override
  State<AIHistoryScreen> createState() => _AIHistoryScreenState();
}

class _AIHistoryScreenState extends State<AIHistoryScreen> {
  final List<List<String>> _historyItems = [
    ['Perawatan setelah vaksin', 'Hari ini · 09.32'],
    ['Nutrisi kucing usia 2 tahun', 'Kemarin · 18.10'],
    ['Persiapan sebelum ke klinik', '8 November · 11.24'],
  ];

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(
              title: 'Riwayat Tanya AI',
              onBack: () => widget.onNavigate('ai'),
              action: IconButton(
                icon: VetIcon(name: VetIconName.plus, size: 20, color: palette.primary),
                onPressed: () => widget.onNavigate('ai'),
              ),
            ),
            Expanded(
              child: _historyItems.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(AppConstants.mascotPath, width: 100, height: 100),
                          const SizedBox(height: 14),
                          Text('Belum ada percakapan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: palette.ink)),
                          const SizedBox(height: 6),
                          Text('Mulai tanyakan informasi umum tentang perawatan hewan.', style: TextStyle(fontSize: 13, color: palette.muted)),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: _historyItems.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = _historyItems[index];
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                          ),
                          child: Row(
                            children: [
                              VetIcon(name: VetIconName.spark, size: 18, color: palette.primary),
                              const SizedBox(width: 14),
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => widget.onNavigate('ai'),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item[0], style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: palette.ink)),
                                      Text(item[1], style: TextStyle(fontSize: 11.5, color: palette.muted)),
                                    ],
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.close, size: 16, color: Colors.grey),
                                onPressed: () {
                                  setState(() => _historyItems.removeAt(index));
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class AISettingsScreen extends StatefulWidget {
  final Function(String screen) onNavigate;

  const AISettingsScreen({super.key, required this.onNavigate});

  @override
  State<AISettingsScreen> createState() => _AISettingsScreenState();
}

class _AISettingsScreenState extends State<AISettingsScreen> {
  bool _useProfile = true;
  bool _useMedicalRecords = false;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(
                title: 'Pengaturan Tanya AI',
                onBack: () => widget.onNavigate('ai'),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                ),
                child: Row(
                  children: [
                    Image.asset(AppConstants.mascotPath, width: 64, height: 64, fit: BoxFit.contain),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Asisten Hewan Cerdas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: palette.ink)),
                          const SizedBox(height: 4),
                          Text('Atur konteks yang boleh digunakan untuk membantu menjawab pertanyaan.', style: TextStyle(fontSize: 12, color: palette.muted, height: 1.35)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              _buildSwitchRow(
                icon: VetIconName.paw,
                title: 'Gunakan profil Mochi',
                subtitle: 'Nama, jenis, usia, dan berat dasar untuk rekomendasi.',
                value: _useProfile,
                onChanged: (v) => setState(() => _useProfile = v),
                palette: palette,
              ),
              const SizedBox(height: 12),
              _buildSwitchRow(
                icon: VetIconName.heart,
                title: 'Gunakan riwayat rekam medis',
                subtitle: 'Hanya informasi medis yang telah disetujui klinik.',
                value: _useMedicalRecords,
                onChanged: (v) => setState(() => _useMedicalRecords = v),
                palette: palette,
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: palette.surface2,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tentang Batasan AI', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: palette.ink)),
                    const SizedBox(height: 6),
                    Text(
                      'Tanya AI memberikan edukasi dan panduan pertolongan pertama secara umum. AI tidak mendiagnosis penyakit, tidak meresepkan obat keras, dan bukan pengganti dokter hewan.',
                      style: TextStyle(fontSize: 12.5, color: palette.muted, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Seluruh riwayat percakapan AI telah dihapus')),
                    );
                  },
                  child: const Text('Hapus Semua Riwayat AI', style: TextStyle(color: Color(0xFFD32F2F), fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchRow({
    required VetIconName icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required VetThemePalette palette,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          VetIcon(name: icon, size: 22, color: palette.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: palette.ink)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 12, color: palette.muted)),
              ],
            ),
          ),
          Switch(
            value: value,
            activeTrackColor: palette.primary,
            activeThumbColor: Colors.white,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

