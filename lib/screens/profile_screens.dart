import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/theme_provider.dart';
import '../core/icons/vet_icons.dart';
import '../data/mock_data.dart';
import '../widgets/custom_header.dart';
import '../widgets/custom_buttons.dart';

class ProfileScreen extends StatelessWidget {
  final Function(String screen) onNavigate;

  const ProfileScreen({super.key, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final user = MockData.userProfile;

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomHeader(
                title: 'Profil Saya',
                action: GestureDetector(
                  onTap: () => onNavigate('settings'),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: palette.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                    ),
                    child: Center(
                      child: VetIcon(
                        name: VetIconName.settings,
                        size: 20,
                        color: palette.ink,
                      ),
                    ),
                  ),
                ),
              ),

              // Profile Head
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: palette.muted.withValues(alpha: 0.12)),
                    boxShadow: [
                      BoxShadow(
                        color: palette.ink.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              color: palette.peach.withValues(alpha: 0.35),
                              shape: BoxShape.circle,
                              border: Border.all(color: palette.primary.withValues(alpha: 0.3), width: 2),
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                AppConstants.mascotPath,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: () => onNavigate('profileEdit'),
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: palette.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: palette.surface, width: 2),
                                ),
                                child: const Center(
                                  child: VetIcon(
                                    name: VetIconName.camera,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        user.name,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: palette.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${user.email} · ${user.phone}',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: palette.muted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      GestureDetector(
                        onTap: () => onNavigate('profileEdit'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                          decoration: BoxDecoration(
                            color: palette.surface2,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              VetIcon(name: VetIconName.edit, size: 14, color: palette.primary),
                              const SizedBox(width: 6),
                              Text(
                                'Edit profil',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: palette.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Summary Stats Card (2 Hewan, 12 Kunjungan, 8 Rekam Medis)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: palette.muted.withValues(alpha: 0.12)),
                  ),
                  child: Row(
                    children: [
                      _buildSummaryItem(
                        context: context,
                        count: '${user.petCount}',
                        label: 'Hewan',
                        onTap: () => onNavigate('pets'),
                      ),
                      Container(
                        width: 1,
                        height: 36,
                        color: palette.muted.withValues(alpha: 0.15),
                      ),
                      _buildSummaryItem(
                        context: context,
                        count: '${user.visitCount}',
                        label: 'Kunjungan',
                        onTap: () => onNavigate('history'),
                      ),
                      Container(
                        width: 1,
                        height: 36,
                        color: palette.muted.withValues(alpha: 0.15),
                      ),
                      _buildSummaryItem(
                        context: context,
                        count: '${user.recordCount}',
                        label: 'Rekam medis',
                        onTap: () => onNavigate('medical'),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Menu Options Card
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: palette.muted.withValues(alpha: 0.12)),
                  ),
                  child: Column(
                    children: [
                      _buildMenuItem(
                        context: context,
                        icon: VetIconName.paw,
                        title: 'Hewan Peliharaan',
                        subtitle: 'Kelola profil hewan',
                        onTap: () => onNavigate('pets'),
                      ),
                      _buildDivider(palette),
                      _buildMenuItem(
                        context: context,
                        icon: VetIconName.card,
                        title: 'Pembayaran',
                        subtitle: 'Tagihan dan riwayat transaksi',
                        onTap: () => onNavigate('payments'),
                      ),
                      _buildDivider(palette),
                      _buildMenuItem(
                        context: context,
                        icon: VetIconName.heart,
                        title: 'Data Kesehatan',
                        subtitle: 'Rekam medis, vaksin, resep obat',
                        onTap: () => onNavigate('medical'),
                      ),
                      _buildDivider(palette),
                      _buildMenuItem(
                        context: context,
                        icon: VetIconName.settings,
                        title: 'Pengaturan',
                        subtitle: 'Tema, privasi, keamanan',
                        onTap: () => onNavigate('settings'),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Danger Link
              Center(
                child: TextButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: palette.surface,
                        title: Text('Hapus profil hewan?', style: TextStyle(color: palette.ink, fontWeight: FontWeight.bold)),
                        content: Text(
                          'Tindakan ini tidak dapat dibatalkan. Riwayat kesehatan hewan akan dihapus.',
                          style: TextStyle(color: palette.muted),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text('Batal', style: TextStyle(color: palette.muted)),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Profil hewan dihapus')),
                              );
                            },
                            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text(
                    'Hapus profil hewan',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.redAccent,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Logout Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Anda berhasil keluar')),
                    );
                    onNavigate('login');
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: palette.muted.withValues(alpha: 0.2)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      VetIcon(name: VetIconName.logout, size: 18, color: palette.ink),
                      const SizedBox(width: 8),
                      Text(
                        'Keluar dari akun',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: palette.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryItem({
    required BuildContext context,
    required String count,
    required String label,
    required VoidCallback onTap,
  }) {
    final palette = ThemeScope.of(context);
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          children: [
            Text(
              count,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: palette.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: palette.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider(VetThemePalette palette) {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      color: palette.muted.withValues(alpha: 0.1),
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required VetIconName icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final palette = ThemeScope.of(context);
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: palette.surface2,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Center(
          child: VetIcon(name: icon, size: 18, color: palette.primary),
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: palette.ink,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 11.5,
          color: palette.muted,
        ),
      ),
      trailing: VetIcon(
        name: VetIconName.chevron,
        size: 16,
        color: palette.muted,
      ),
    );
  }
}

class ProfileEditScreen extends StatefulWidget {
  final Function(String screen) onNavigate;

  const ProfileEditScreen({super.key, required this.onNavigate});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _addressController;

  @override
  void initState() {
    super.initState();
    final user = MockData.userProfile;
    _nameController = TextEditingController(text: user.name);
    _emailController = TextEditingController(text: user.email);
    _phoneController = TextEditingController(text: user.phone);
    _addressController = TextEditingController(text: user.address);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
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
              title: 'Edit Profil',
              onBack: () => widget.onNavigate('profile'),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  children: [
                    // Avatar Picker
                    GestureDetector(
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Pilih foto dari galeri')),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: palette.muted.withValues(alpha: 0.15)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: palette.peach.withValues(alpha: 0.35),
                                shape: BoxShape.circle,
                              ),
                              child: ClipOval(
                                child: Image.asset(AppConstants.mascotPath, fit: BoxFit.cover),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Ganti foto profil',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: palette.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Format JPG, PNG maksimal 2MB',
                                    style: TextStyle(fontSize: 11.5, color: palette.muted),
                                  ),
                                ],
                              ),
                            ),
                            VetIcon(name: VetIconName.camera, size: 20, color: palette.muted),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Inputs
                    _buildTextField(label: 'Nama lengkap', controller: _nameController),
                    const SizedBox(height: 14),
                    _buildTextField(label: 'Email', controller: _emailController, keyboardType: TextInputType.emailAddress),
                    const SizedBox(height: 14),
                    _buildTextField(label: 'Nomor telepon', controller: _phoneController, keyboardType: TextInputType.phone),
                    const SizedBox(height: 14),
                    _buildTextField(label: 'Alamat', controller: _addressController, maxLines: 2),
                    const SizedBox(height: 28),

                    PrimaryButton(
                      text: 'Simpan Perubahan',
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Profil berhasil diperbarui')),
                        );
                        widget.onNavigate('profile');
                      },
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

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    final palette = ThemeScope.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: palette.ink,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: TextStyle(fontSize: 14, color: palette.ink),
          decoration: InputDecoration(
            filled: true,
            fillColor: palette.surface,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: palette.muted.withValues(alpha: 0.15)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: palette.primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

