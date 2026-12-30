import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/network/api_client.dart';
import '../core/theme/theme_provider.dart';
import '../state/app_controller.dart';
import '../widgets/custom_badge.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_header.dart';
import '../widgets/vet_logo.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.onNavigate});

  final ValueChanged<String> onNavigate;

  Future<void> _showEmailVerificationDialog(
    BuildContext context,
    AppController app,
  ) async {
    final tokenCtrl = TextEditingController();
    String? feedback;
    bool busy = false;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final palette = ThemeScope.of(ctx);
          return AlertDialog(
            backgroundColor: palette.surface,
            title: Text(
              'Verifikasi Email Akun',
              style: TextStyle(color: palette.ink, fontWeight: FontWeight.w800),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Masukkan token verifikasi dari email Anda, atau kirim ulang tautan verifikasi ke ${app.currentUser?.email ?? ''}.',
                    style: TextStyle(fontSize: 12.5, color: palette.muted),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: tokenCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Token Verifikasi Email',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (feedback != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      feedback!,
                      style: TextStyle(fontSize: 12, color: palette.primary),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: busy
                    ? null
                    : () async {
                        setDialogState(() {
                          busy = true;
                          feedback = null;
                        });
                        try {
                          final res = await app.resendEmailVerification();
                          setDialogState(() {
                            busy = false;
                            feedback = res.message.isNotEmpty
                                ? res.message
                                : (res.smtpConfigured && res.mailStatus == 'sent'
                                    ? 'Email verifikasi telah dikirim ulang.'
                                    : 'SMTP belum terkonfigurasi di server.');
                          });
                        } on ApiException catch (e) {
                          setDialogState(() {
                            busy = false;
                            feedback = e.displayMessage;
                          });
                        }
                      },
                child: const Text('Kirim Ulang'),
              ),
              TextButton(
                onPressed: busy ? null : () => Navigator.of(ctx).pop(),
                child: const Text('Tutup'),
              ),
              ElevatedButton(
                onPressed: busy
                    ? null
                    : () async {
                        final token = tokenCtrl.text.trim();
                        if (token.isEmpty) {
                          setDialogState(() => feedback = 'Masukkan token verifikasi.');
                          return;
                        }
                        setDialogState(() {
                          busy = true;
                          feedback = null;
                        });
                        try {
                          await app.verifyEmailToken(token);
                          if (ctx.mounted) Navigator.of(ctx).pop();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Email akun berhasil diverifikasi.'),
                              ),
                            );
                          }
                        } on ApiException catch (e) {
                          setDialogState(() {
                            busy = false;
                            feedback = e.displayMessage;
                          });
                        }
                      },
                child: Text(busy ? 'Memproses...' : 'Verifikasi'),
              ),
            ],
          );
        },
      ),
    );
    tokenCtrl.dispose();
  }

  Future<void> _confirmLogout(BuildContext context, AppController app) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
        content: const Text(
            'Token sesi pada perangkat ini akan dicabut dari server.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    await app.logout();
    if (context.mounted) {
      onNavigate('welcome');
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final user = app.currentUser;

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const VetLogo(compact: true, size: 32),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(
                          'Profil Saya',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: palette.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                CircleIconButton(
                  icon: Icons.settings_outlined,
                  onPressed: () => onNavigate('settings'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: [
                  UserAvatar(
                    size: 64,
                    imageUrl: user?.avatarUrl,
                    initials: user?.initials ?? 'PO',
                    fontSize: 20,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? 'Pet Owner',
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: palette.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? '-',
                          style: TextStyle(fontSize: 12.5, color: palette.muted),
                        ),
                        if (user?.phone.isNotEmpty == true)
                          Text(
                            user!.phone,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: palette.primary),
                          ),
                        const SizedBox(height: 6),
                        CustomBadge(
                          text: user?.isEmailVerified == true
                              ? 'Email Terverifikasi'
                              : 'Email Belum Terverifikasi',
                          tone: user?.isEmailVerified == true ? 'sage' : 'yellow',
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.edit_outlined, color: palette.primary),
                    onPressed: () => onNavigate('profile-edit'),
                  ),
                ],
              ),
            ),
            if (user != null && !user.isEmailVerified) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: palette.yellow.withValues(alpha: 0.7),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Verifikasi Email Belum Selesai',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: palette.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Verifikasi alamat email untuk keamanan akun dan pemulihan akses.',
                            style: TextStyle(fontSize: 11.5, color: palette.muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () =>
                          _showEmailVerificationDialog(context, app),
                      child: const Text('Verifikasi'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _ProfileMetricTile(
                    label: 'Hewan',
                    value: '${app.pets.length}',
                    onTap: () => onNavigate('pets'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ProfileMetricTile(
                    label: 'Janji Temu',
                    value: '${app.appointments.length}',
                    onTap: () => onNavigate('history'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ProfileMetricTile(
                    label: 'Tagihan',
                    value: '${app.invoices.length}',
                    onTap: () => onNavigate('payments'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Material(
              color: palette.surface,
              borderRadius: BorderRadius.circular(20),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  _MenuRow(
                    icon: Icons.pets_rounded,
                    label: 'Hewan Peliharaan Saya',
                    onTap: () => onNavigate('pets'),
                  ),
                  const Divider(height: 1),
                  _MenuRow(
                    icon: Icons.medical_information_outlined,
                    label: 'Buku Medis, Vaksin & Resep',
                    onTap: () => onNavigate('medical'),
                  ),
                  const Divider(height: 1),
                  _MenuRow(
                    icon: Icons.payments_outlined,
                    label: 'Tagihan & Bukti Pembayaran',
                    onTap: () => onNavigate('payments'),
                  ),
                  const Divider(height: 1),
                  _MenuRow(
                    icon: Icons.tune_rounded,
                    label: 'Pengaturan Akun & Privasi',
                    onTap: () => onNavigate('settings'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SecondaryButton(
              text: 'Keluar dari Akun',
              onPressed: () => _confirmLogout(context, app),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  Uint8List? _avatarBytes;
  String? _avatarName;
  bool _initDone = false;
  bool _saving = false;
  String? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initDone) {
      _initDone = true;
      final user = AppStateScope.of(context).currentUser;
      if (user != null) {
        _nameCtrl.text = user.name;
        _emailCtrl.text = user.email;
        _phoneCtrl.text = user.phone;
        _addressCtrl.text = user.address;
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 900,
        maxHeight: 900,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 2 * 1024 * 1024) {
        setState(() => _error = 'Ukuran foto profil maksimal 2 MB.');
        return;
      }
      setState(() {
        _error = null;
        _avatarBytes = bytes;
        _avatarName = picked.name.isNotEmpty ? picked.name : 'avatar.jpg';
      });
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Gagal memilih foto dari galeri. Pastikan izin akses foto diaktifkan.');
      }
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await AppStateScope.of(context).updateProfile(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        avatarFile: _avatarBytes != null && _avatarName != null
            ? MultipartUploadFile(
                field: 'avatar',
                filename: _avatarName!,
                bytes: _avatarBytes!,
              )
            : null,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui.')),
      );
      widget.onBack();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.displayMessage);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final user = AppStateScope.of(context).currentUser;

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(title: 'Edit Profil', onBack: widget.onBack),
              const SizedBox(height: 18),
              Center(
                child: GestureDetector(
                  onTap: _pickAvatar,
                  child: Stack(
                    children: [
                      UserAvatar(
                        size: 88,
                        imageBytes: _avatarBytes,
                        imageUrl: user?.avatarUrl,
                        initials: user?.initials ?? 'PO',
                        fontSize: 22,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: CircleAvatar(
                          radius: 15,
                          backgroundColor: palette.primary,
                          child: const Icon(Icons.camera_alt,
                              size: 15, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 18),
              _Field('Nama Lengkap', _nameCtrl),
              const SizedBox(height: 12),
              _Field('Email', _emailCtrl,
                  keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 12),
              _Field('Nomor HP / WhatsApp', _phoneCtrl,
                  keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              _Field('Alamat', _addressCtrl, maxLines: 2),
              const SizedBox(height: 24),
              PrimaryButton(
                text: _saving ? 'Menyimpan...' : 'Simpan Perubahan',
                isLoading: _saving,
                onPressed: _saving ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileMetricTile extends StatelessWidget {
  const _ProfileMetricTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: palette.primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(fontSize: 11.5, color: palette.muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return ListTile(
      leading: Icon(icon, color: palette.primary),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: palette.ink,
        ),
      ),
      trailing: Icon(Icons.chevron_right_rounded, color: palette.muted),
      onTap: onTap,
    );
  }
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.ctrl, {this.keyboardType, this.maxLines = 1});
  final String label;
  final TextEditingController ctrl;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
              fontSize: 12.5, fontWeight: FontWeight.w700, color: palette.ink),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: ctrl,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            filled: true,
            fillColor: palette.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
