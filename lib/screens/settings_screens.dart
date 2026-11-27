import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/theme_provider.dart';
import '../core/icons/vet_icons.dart';
import '../widgets/custom_header.dart';
import '../widgets/custom_badge.dart';
import '../widgets/custom_buttons.dart';

class SettingsScreen extends StatelessWidget {
  final Function(String screen) onNavigate;

  const SettingsScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    final List<Map<String, dynamic>> menuItems = [
      {
        'icon': VetIconName.bell,
        'title': 'Notifikasi',
        'subtitle': 'Booking, antrean, dan pengingat',
        'target': 'notificationSettings',
      },
      {
        'icon': VetIconName.moon,
        'title': 'Tema Aplikasi',
        'subtitle': palette.name,
        'target': 'themes',
      },
      {
        'icon': VetIconName.globe,
        'title': 'Bahasa',
        'subtitle': 'Bahasa Indonesia',
        'target': null,
      },
      {
        'icon': VetIconName.lock,
        'title': 'Keamanan',
        'subtitle': 'Kata sandi dan perangkat',
        'target': 'security',
      },
      {
        'icon': VetIconName.shield,
        'title': 'Privasi',
        'subtitle': 'Izin rekam medis dan AI',
        'target': 'privacy',
      },
      {
        'icon': VetIconName.help,
        'title': 'Bantuan & FAQ',
        'subtitle': 'Pusat bantuan',
        'target': 'help',
      },
      {
        'icon': VetIconName.history,
        'title': 'Status & Pemulihan',
        'subtitle': 'Kosong, memuat, dan kesalahan',
        'target': 'states',
      },
      {
        'icon': VetIconName.paw,
        'title': 'Tentang VetClinic.io',
        'subtitle': 'Versi 1.0.0',
        'target': 'help',
      },
    ];

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(
              title: 'Pengaturan',
              onBack: () => onNavigate('profile'),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: palette.muted.withValues(alpha: 0.12)),
                      ),
                      child: Column(
                        children: menuItems.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final item = entry.value;
                          final isLast = idx == menuItems.length - 1;

                          return Column(
                            children: [
                              ListTile(
                                onTap: () {
                                  if (item['target'] != null) {
                                    onNavigate(item['target'] as String);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Pilihan bahasa tersimpan')),
                                    );
                                  }
                                },
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                leading: Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: palette.surface2,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: VetIcon(
                                      name: item['icon'] as VetIconName,
                                      size: 18,
                                      color: palette.primary,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  item['title'] as String,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: palette.ink,
                                  ),
                                ),
                                subtitle: Text(
                                  item['subtitle'] as String,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: palette.muted,
                                  ),
                                ),
                                trailing: VetIcon(
                                  name: VetIconName.chevron,
                                  size: 16,
                                  color: palette.muted,
                                ),
                              ),
                              if (!isLast)
                                Container(
                                  height: 1,
                                  margin: const EdgeInsets.symmetric(horizontal: 16),
                                  color: palette.muted.withValues(alpha: 0.1),
                                ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'VetClinic.io menjaga pengalaman kesehatan hewan tetap aman, ramah, dan mudah dipahami.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: palette.muted,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ThemesScreen extends StatefulWidget {
  final Function(String screen) onNavigate;

  const ThemesScreen({super.key, required this.onNavigate});

  @override
  State<ThemesScreen> createState() => _ThemesScreenState();
}

class _ThemesScreenState extends State<ThemesScreen> {
  late String _selectedThemeId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _selectedThemeId = ThemeScope.of(context).id;
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final themeController = ThemeScope.controllerOf(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(
              title: 'Tema Aplikasi',
              onBack: () => widget.onNavigate('settings'),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pilih tampilan yang paling nyaman. Tata letak dan fungsi tetap sama.',
                      style: TextStyle(fontSize: 13, color: palette.muted, height: 1.4),
                    ),
                    const SizedBox(height: 18),

                    // Grid of 6 themes
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.95,
                      ),
                      itemCount: AppThemes.allThemes.length,
                      itemBuilder: (context, index) {
                        final t = AppThemes.allThemes[index];
                        final isSelected = _selectedThemeId == t.id;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedThemeId = t.id;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: palette.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected ? palette.primary : palette.muted.withValues(alpha: 0.15),
                                width: isSelected ? 2 : 1,
                              ),
                              boxShadow: [
                                if (isSelected)
                                  BoxShadow(
                                    color: palette.primary.withValues(alpha: 0.15),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                              ],
                            ),
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Theme Visual Preview Mini-Card
                                Container(
                                  height: 64,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: t.bg,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: t.muted.withValues(alpha: 0.2)),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                                  child: Row(
                                    children: [
                                      Image.asset(AppConstants.mascotPath, width: 32, height: 32),
                                      const Spacer(),
                                      Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Container(
                                            width: 32,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: t.primary,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                          ),
                                          const SizedBox(height: 5),
                                          Container(
                                            width: 20,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: t.sage,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      t.name,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: palette.ink,
                                      ),
                                    ),
                                    if (isSelected)
                                      Container(
                                        width: 18,
                                        height: 18,
                                        decoration: BoxDecoration(
                                          color: palette.primary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Center(
                                          child: VetIcon(
                                            name: VetIconName.check,
                                            size: 11,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                const Spacer(),
                                // Color dots palette
                                Row(
                                  children: [
                                    _buildColorDot(t.bg),
                                    _buildColorDot(t.primary),
                                    _buildColorDot(t.sage),
                                    _buildColorDot(t.peach),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 18),

                    // Preview Info Card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                      ),
                      child: Row(
                        children: [
                          VetIcon(name: VetIconName.spark, size: 20, color: palette.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Pratinjau tema ${AppThemes.getById(_selectedThemeId).name}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: palette.ink,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Warna akan diterapkan ke seluruh aplikasi.',
                                  style: TextStyle(fontSize: 11.5, color: palette.muted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
            // Sticky Action Button
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: palette.surface,
                boxShadow: [
                  BoxShadow(
                    color: palette.ink.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: PrimaryButton(
                  text: 'Terapkan Tema',
                  onPressed: () {
                    themeController.setTheme(_selectedThemeId);
                    final name = AppThemes.getById(_selectedThemeId).name;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Tema $name berhasil diterapkan')),
                    );
                    widget.onNavigate('settings');
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColorDot(Color color) {
    return Container(
      width: 12,
      height: 12,
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black12, width: 0.5),
      ),
    );
  }
}

class PreferenceScreen extends StatefulWidget {
  final String type; // 'notifications' | 'security' | 'help'
  final Function(String screen) onNavigate;

  const PreferenceScreen({
    super.key,
    required this.type,
    required this.onNavigate,
  });

  @override
  State<PreferenceScreen> createState() => _PreferenceScreenState();
}

class _PreferenceScreenState extends State<PreferenceScreen> {
  // Notification states
  final Map<String, bool> _notificationToggles = {
    'Booking': true,
    'Vaksinasi': true,
    'Follow-up': false,
    'Antrean': true,
    'Pembayaran': true,
  };

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    if (widget.type == 'help') {
      return Scaffold(
        backgroundColor: palette.bg,
        body: SafeArea(
          child: Column(
            children: [
              CustomHeader(
                title: 'Bantuan & Tentang',
                onBack: () => widget.onNavigate('settings'),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Column(
                    children: [
                      // Help Hero
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: palette.muted.withValues(alpha: 0.12)),
                        ),
                        child: Row(
                          children: [
                            Image.asset(AppConstants.mascotPath, width: 68, height: 68),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Ada yang bisa kami bantu?',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: palette.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Temukan jawaban atau hubungi tim dukungan VetClinic.io.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: palette.muted,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Search Box
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                        ),
                        child: Row(
                          children: [
                            VetIcon(name: VetIconName.search, size: 18, color: palette.muted),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: 'Cari topik bantuan',
                                  hintStyle: TextStyle(color: palette.muted, fontSize: 13),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // FAQ Accordions
                      ...[
                        'Bagaimana cara membuat booking?',
                        'Bagaimana rekam medis lintas klinik bekerja?',
                        'Cara mengubah atau membatalkan booking',
                        'Tentang Tanya AI dan batasannya',
                      ].map((faq) => Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: palette.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: palette.muted.withValues(alpha: 0.12)),
                            ),
                            child: Theme(
                              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                              child: ExpansionTile(
                                title: Text(
                                  faq,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: palette.ink,
                                  ),
                                ),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(left: 16, right: 16, bottom: 14),
                                    child: Text(
                                      'Buka fitur terkait dari Beranda atau Profil. Data kesehatan hanya ditampilkan berdasarkan izin pemilik dan persetujuan klinik.',
                                      style: TextStyle(fontSize: 12.5, color: palette.muted, height: 1.4),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )),

                      const SizedBox(height: 20),
                      SecondaryButton(
                        text: 'Hubungi Dukungan',
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Permintaan bantuan dikirim')),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'VetClinic.io · Versi 1.0.0',
                        style: TextStyle(fontSize: 11.5, color: palette.muted),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (widget.type == 'security') {
      return Scaffold(
        backgroundColor: palette.bg,
        body: SafeArea(
          child: Column(
            children: [
              CustomHeader(
                title: 'Keamanan Akun',
                onBack: () => widget.onNavigate('settings'),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Column(
                    children: [
                      // Security Score
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: palette.muted.withValues(alpha: 0.12)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: palette.sage.withValues(alpha: 0.5),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: VetIcon(name: VetIconName.shield, size: 28, color: palette.primary),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const CustomBadge(text: 'Aman', tone: 'sage'),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Perlindungan akun aktif',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: palette.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Kata sandi diperbarui 30 hari lalu.',
                                    style: TextStyle(fontSize: 12, color: palette.muted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      Container(
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: palette.muted.withValues(alpha: 0.12)),
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              onTap: () => widget.onNavigate('reset'),
                              leading: VetIcon(name: VetIconName.lock, size: 20, color: palette.primary),
                              title: Text(
                                'Ubah kata sandi',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: palette.ink),
                              ),
                              subtitle: Text(
                                'Perbarui kata sandi secara berkala',
                                style: TextStyle(fontSize: 12, color: palette.muted),
                              ),
                              trailing: VetIcon(name: VetIconName.chevron, size: 16, color: palette.muted),
                            ),
                            Container(
                              height: 1,
                              margin: const EdgeInsets.symmetric(horizontal: 16),
                              color: palette.muted.withValues(alpha: 0.1),
                            ),
                            ListTile(
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Sesi perangkat lain telah dikeluarkan')),
                                );
                              },
                              leading: VetIcon(name: VetIconName.logout, size: 20, color: palette.primary),
                              title: Text(
                                'Perangkat aktif',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: palette.ink),
                              ),
                              subtitle: Text(
                                '1 perangkat Android',
                                style: TextStyle(fontSize: 12, color: palette.muted),
                              ),
                              trailing: VetIcon(name: VetIconName.chevron, size: 16, color: palette.muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Default: 'notifications'
    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(
              title: 'Pengaturan Notifikasi',
              onBack: () => widget.onNavigate('settings'),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pilih informasi yang ingin Anda terima dari VetClinic.io.',
                      style: TextStyle(fontSize: 13, color: palette.muted),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: palette.muted.withValues(alpha: 0.12)),
                      ),
                      child: Column(
                        children: _notificationToggles.entries.map((entry) {
                          final name = entry.key;
                          final isChecked = entry.value;

                          VetIconName icon = VetIconName.bell;
                          if (name == 'Antrean') icon = VetIconName.qr;
                          if (name == 'Pembayaran') icon = VetIconName.card;

                          return SwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            secondary: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: palette.surface2,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: VetIcon(name: icon, size: 18, color: palette.primary),
                              ),
                            ),
                            title: Text(
                              'Notifikasi $name',
                              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: palette.ink),
                            ),
                            subtitle: Text(
                              'Informasi dan pembaruan terkait ${name.toLowerCase()}.',
                              style: TextStyle(fontSize: 11.5, color: palette.muted),
                            ),
                            activeTrackColor: palette.primary,
                            activeThumbColor: Colors.white,
                            value: isChecked,
                            onChanged: (val) {
                              setState(() {
                                _notificationToggles[name] = val;
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Pengaturan notifikasi disimpan')),
                              );
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PrivacyScreen extends StatefulWidget {
  final Function(String screen) onNavigate;

  const PrivacyScreen({super.key, required this.onNavigate});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  bool _shareRecords = true;
  bool _aiContext = false;
  bool _healthReminder = true;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(
              title: 'Privasi & Persetujuan',
              onBack: () => widget.onNavigate('settings'),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  children: [
                    // Privacy Hero
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: palette.muted.withValues(alpha: 0.12)),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: palette.primary.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: VetIcon(name: VetIconName.shield, size: 32, color: palette.primary),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Data Anda, kendali Anda',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: palette.ink,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Atur bagaimana data kesehatan hewan digunakan untuk memberi pengalaman yang lebih baik.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: palette.muted,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Switches
                    Container(
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: palette.muted.withValues(alpha: 0.12)),
                      ),
                      child: Column(
                        children: [
                          SwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            secondary: VetIcon(name: VetIconName.heart, size: 20, color: palette.primary),
                            title: Text('Rekam medis lintas klinik', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: palette.ink)),
                            subtitle: Text('Izinkan klinik mitra melihat riwayat yang disetujui saat kunjungan.', style: TextStyle(fontSize: 11.5, color: palette.muted)),
                            activeTrackColor: palette.primary,
                            activeThumbColor: Colors.white,
                            value: _shareRecords,
                            onChanged: (v) {
                              setState(() => _shareRecords = v);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Persetujuan rekam medis diperbarui')),
                              );
                            },
                          ),
                          Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 16), color: palette.muted.withValues(alpha: 0.1)),
                          SwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            secondary: VetIcon(name: VetIconName.spark, size: 20, color: palette.primary),
                            title: Text('Konteks untuk AI', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: palette.ink)),
                            subtitle: Text('AI dapat menggunakan profil dasar hewan untuk jawaban yang lebih relevan.', style: TextStyle(fontSize: 11.5, color: palette.muted)),
                            activeTrackColor: palette.primary,
                            activeThumbColor: Colors.white,
                            value: _aiContext,
                            onChanged: (v) {
                              setState(() => _aiContext = v);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Persetujuan AI diperbarui')),
                              );
                            },
                          ),
                          Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 16), color: palette.muted.withValues(alpha: 0.1)),
                          SwitchListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            secondary: VetIcon(name: VetIconName.bell, size: 20, color: palette.primary),
                            title: Text('Pengingat kesehatan', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: palette.ink)),
                            subtitle: Text('Gunakan jadwal perawatan untuk membuat pengingat.', style: TextStyle(fontSize: 11.5, color: palette.muted)),
                            activeTrackColor: palette.primary,
                            activeThumbColor: Colors.white,
                            value: _healthReminder,
                            onChanged: (v) {
                              setState(() => _healthReminder = v);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Persetujuan pengingat diperbarui')),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Notice card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: palette.surface2,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                      ),
                      child: Row(
                        children: [
                          VetIcon(name: VetIconName.lock, size: 18, color: palette.muted),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Catatan internal klinik tidak pernah ditampilkan. Anda hanya melihat informasi yang disetujui oleh klinik asal.',
                              style: TextStyle(fontSize: 12, color: palette.muted, height: 1.4),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class UIStatesScreen extends StatefulWidget {
  final Function(String screen) onNavigate;

  const UIStatesScreen({super.key, required this.onNavigate});

  @override
  State<UIStatesScreen> createState() => _UIStatesScreenState();
}

class _UIStatesScreenState extends State<UIStatesScreen> {
  String _state = 'empty'; // 'empty' | 'loading' | 'error'

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(
              title: 'Status Aplikasi',
              onBack: () => widget.onNavigate('settings'),
            ),
            // Segment
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                ),
                child: Row(
                  children: [
                    _buildSegmentButton('empty', 'Kosong'),
                    _buildSegmentButton('loading', 'Memuat'),
                    _buildSegmentButton('error', 'Kesalahan'),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: _buildCurrentStateView(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentButton(String key, String label) {
    final palette = ThemeScope.of(context);
    final isSel = _state == key;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _state = key),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSel ? palette.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isSel ? Colors.white : palette.muted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentStateView() {
    final palette = ThemeScope.of(context);

    if (_state == 'empty') {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(AppConstants.mascotPath, width: 140, height: 140),
          const SizedBox(height: 18),
          Text(
            'Belum ada data',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: palette.ink),
          ),
          const SizedBox(height: 8),
          Text(
            'Data baru akan muncul di sini setelah Anda menggunakan layanan VetClinic.io.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: palette.muted, height: 1.4),
          ),
          const SizedBox(height: 24),
          PrimaryButton(
            text: 'Mulai dengan Booking',
            onPressed: () => widget.onNavigate('booking'),
          ),
        ],
      );
    }

    if (_state == 'loading') {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 20,
            width: 220,
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 16,
            width: 140,
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Menyiapkan data kesehatan Mochi...',
            style: TextStyle(fontSize: 13, color: palette.muted, fontWeight: FontWeight.w600),
          ),
        ],
      );
    }

    // error
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.red.withValues(alpha: 0.12),
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Text(
              '!',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.redAccent),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Koneksi terputus',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: palette.ink),
        ),
        const SizedBox(height: 8),
        Text(
          'Kami belum dapat memuat data. Periksa koneksi Anda lalu coba kembali.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: palette.muted, height: 1.4),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          text: 'Coba Lagi',
          onPressed: () {
            setState(() => _state = 'loading');
            Future.delayed(const Duration(milliseconds: 900), () {
              if (mounted) setState(() => _state = 'empty');
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Mencoba memuat ulang data')),
            );
          },
        ),
      ],
    );
  }
}

