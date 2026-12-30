import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../core/network/api_client.dart';
import '../core/theme/theme_provider.dart';
import '../state/app_controller.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_header.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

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
              CustomHeader(title: 'Pengaturan', onBack: onBack),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    _SettingTile(
                      icon: Icons.person_outline,
                      title: 'Edit Profil Akun',
                      onTap: () => onNavigate('profile-edit'),
                    ),
                    const Divider(height: 1),
                    _SettingTile(
                      icon: Icons.palette_outlined,
                      title: 'Tema Aplikasi',
                      onTap: () => onNavigate('themes'),
                    ),
                    const Divider(height: 1),
                    _SettingTile(
                      icon: Icons.notifications_outlined,
                      title: 'Preferensi Notifikasi',
                      onTap: () => onNavigate('notif-settings'),
                    ),
                    const Divider(height: 1),
                    _SettingTile(
                      icon: Icons.security_outlined,
                      title: 'Keamanan & Kata Sandi',
                      onTap: () => onNavigate('security'),
                    ),
                    const Divider(height: 1),
                    _SettingTile(
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privasi & Persetujuan Medis',
                      onTap: () => onNavigate('privacy'),
                    ),
                    const Divider(height: 1),
                    _SettingTile(
                      icon: Icons.help_outline_rounded,
                      title: 'Pusat Bantuan',
                      onTap: () => onNavigate('help'),
                    ),
                    const Divider(height: 1),
                    _SettingTile(
                      icon: Icons.monitor_heart_outlined,
                      title: 'Status Sinkronisasi API',
                      onTap: () => onNavigate('states'),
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

class ThemesScreen extends StatelessWidget {
  const ThemesScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final themeCtrl = ThemeScope.controllerOf(context);
    final app = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(title: 'Pilih Tema Aplikasi', onBack: onBack),
              const SizedBox(height: 16),
              ...AppThemes.allThemes.map((t) {
                final active = themeCtrl.palette.id == t.id;
                return GestureDetector(
                  onTap: () async {
                    themeCtrl.setTheme(t.id);
                    if (app.currentUser != null) {
                      try {
                        await app.updateProfile(
                          preferences: app.currentUser!.preferences
                              .copyWith(theme: t.id),
                        );
                      } catch (_) {}
                    }
                  },
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: t.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: active ? t.primary : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Row(
                      children: [
                        ...t.previewColors.map(
                          (c) => Container(
                            width: 20,
                            height: 20,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            t.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: t.ink,
                            ),
                          ),
                        ),
                        if (active)
                          Icon(Icons.check_circle_rounded, color: t.primary),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class PreferenceScreen extends StatefulWidget {
  const PreferenceScreen({
    super.key,
    required this.type,
    required this.onBack,
    this.onNavigate,
  });

  final String type;
  final VoidCallback onBack;
  final ValueChanged<String>? onNavigate;

  @override
  State<PreferenceScreen> createState() => _PreferenceScreenState();
}

class _PreferenceScreenState extends State<PreferenceScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final user = app.currentUser;
    final notifPrefs = user?.preferences.notifications;

    String title = 'Preferensi';
    if (widget.type == 'help') title = 'Pusat Bantuan';
    if (widget.type == 'security') title = 'Keamanan Akun';
    if (widget.type == 'notifications') title = 'Pengaturan Notifikasi';

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(title: title, onBack: widget.onBack),
              const SizedBox(height: 16),
              if (widget.type == 'notifications' && notifPrefs != null)
                Container(
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      _PrefSwitch(
                        title: 'Pengingat Janji Temu & Booking',
                        value: notifPrefs.booking,
                        disabled: _busy,
                        onChanged: (v) => _saveNotif(
                          app,
                          user!.preferences.copyWith(
                            notifications: notifPrefs.copyWith(booking: v),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      _PrefSwitch(
                        title: 'Pengingat Jadwal Vaksinasi',
                        value: notifPrefs.vaccine,
                        disabled: _busy,
                        onChanged: (v) => _saveNotif(
                          app,
                          user!.preferences.copyWith(
                            notifications: notifPrefs.copyWith(vaccine: v),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      _PrefSwitch(
                        title: 'Pengingat Kontrol Ulang',
                        value: notifPrefs.followup,
                        disabled: _busy,
                        onChanged: (v) => _saveNotif(
                          app,
                          user!.preferences.copyWith(
                            notifications: notifPrefs.copyWith(followup: v),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      _PrefSwitch(
                        title: 'Pembaruan Antrean Live',
                        value: notifPrefs.queue,
                        disabled: _busy,
                        onChanged: (v) => _saveNotif(
                          app,
                          user!.preferences.copyWith(
                            notifications: notifPrefs.copyWith(queue: v),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                      _PrefSwitch(
                        title: 'Status Tagihan & Pembayaran',
                        value: notifPrefs.payment,
                        disabled: _busy,
                        onChanged: (v) => _saveNotif(
                          app,
                          user!.preferences.copyWith(
                            notifications: notifPrefs.copyWith(payment: v),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              else if (widget.type == 'security') ...[
                Container(
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        leading:
                            Icon(Icons.password_rounded, color: palette.primary),
                        title: const Text('Ubah Kata Sandi'),
                        subtitle: const Text(
                            'Perbarui kata sandi dengan verifikasi sandi lama'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          app.authenticatedPasswordChangeMode = true;
                          widget.onNavigate?.call('reset');
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading:
                            Icon(Icons.devices_outlined, color: palette.primary),
                        title: const Text('Keluar dari Perangkat Lain'),
                        subtitle: const Text(
                            'Cabut semua token Sanctum pada perangkat lain'),
                        onTap: _busy
                            ? null
                            : () async {
                                setState(() => _busy = true);
                                try {
                                  final msg = await app.authRepo
                                      .logoutOtherSessions();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text(msg)));
                                  }
                                } on ApiException catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                            content: Text(e.displayMessage)));
                                  }
                                } finally {
                                  if (mounted) setState(() => _busy = false);
                                }
                              },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Status 2FA Akun: ${user?.twoFactorEnabled == true ? 'Aktif' : 'Tidak aktif'}.\nToken login disimpan terenkripsi menggunakan Keystore/Keychain perangkat, bukan SharedPreferences.',
                    style: TextStyle(fontSize: 12.5, color: palette.muted),
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Bantuan VetClinic.io',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: palette.ink),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '1. Untuk membatalkan atau menjadwalkan ulang janji temu, buka Detail Booking sebelum status check-in.\n2. Pembayaran QRIS & Transfer dikonfirmasi oleh kasir klinik setelah verifikasi mutasi.\n3. Untuk kondisi gawat darurat hewan, hubungi nomor klinik langsung pada halaman Detail Klinik.',
                        style: TextStyle(fontSize: 13, color: palette.muted, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _saveNotif(AppController app, dynamic prefs) async {
    setState(() => _busy = true);
    try {
      await app.updateProfile(preferences: prefs);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.displayMessage)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final user = app.currentUser;
    final privacy = user?.preferences.privacy;
    final activePet = app.selectedPet ??
        (app.pets.isNotEmpty ? app.pets.first : null);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(title: 'Privasi & Persetujuan', onBack: widget.onBack),
              const SizedBox(height: 16),
              if (privacy != null && user != null)
                Container(
                  decoration: BoxDecoration(
                    color: palette.surface,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      _PrefSwitch(
                        title: 'Berbagi Rekam Medis Dasar ke Klinik',
                        value: privacy.shareMedicalRecords,
                        disabled: _saving,
                        onChanged: (v) async {
                          setState(() => _saving = true);
                          try {
                            await app.updateProfile(
                              preferences: user.preferences.copyWith(
                                privacy:
                                    privacy.copyWith(shareMedicalRecords: v),
                              ),
                            );
                          } finally {
                            if (mounted) setState(() => _saving = false);
                          }
                        },
                      ),
                      const Divider(height: 1),
                      _PrefSwitch(
                        title: 'Konteks Tanya AI Veteriner',
                        value: privacy.aiContext,
                        disabled: _saving,
                        onChanged: (v) async {
                          setState(() => _saving = true);
                          try {
                            await app.updateProfile(
                              preferences: user.preferences.copyWith(
                                privacy: privacy.copyWith(aiContext: v),
                              ),
                            );
                          } finally {
                            if (mounted) setState(() => _saving = false);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              if (activePet != null &&
                  activePet.numericId != null &&
                  app.clinics.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  'Persetujuan Rekam Medis (${activePet.name})',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w800,
                    color: palette.ink,
                  ),
                ),
                const SizedBox(height: 10),
                ...app.clinics.map((c) {
                  final cid = c.numericId;
                  if (cid == null) return const SizedBox.shrink();
                  final key = '${activePet.numericId}:$cid';
                  final allowed = app.clinicConsentOverrides[key] ?? true;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: SwitchListTile(
                      title: Text(c.name,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: const Text(
                          'Izinkan klinik ini membaca riwayat RME hewan'),
                      value: allowed,
                      onChanged: _saving
                          ? null
                          : (v) async {
                              setState(() => _saving = true);
                              try {
                                await app.updatePetConsent(
                                  petId: activePet.numericId!,
                                  clinicId: cid,
                                  shareMedicalRecords: v,
                                );
                              } on ApiException catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(e.displayMessage)));
                                }
                              } finally {
                                if (mounted) setState(() => _saving = false);
                              }
                            },
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class UIStatesScreen extends StatelessWidget {
  const UIStatesScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(title: 'Diagnostik API', onBack: onBack),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DiagRow('Base URL', app.apiClient.baseUrl),
                    _DiagRow('Status Sesi',
                        app.isAuthenticated ? 'Terautentikasi' : 'Belum Login'),
                    _DiagRow('Hewan Terdaftar', '${app.pets.length}'),
                    _DiagRow('Klinik Aktif', '${app.clinics.length}'),
                    _DiagRow('Janji Temu', '${app.appointments.length}'),
                    _DiagRow('Rekam Medis', '${app.medicalRecords.length}'),
                    _DiagRow('Invoice', '${app.invoices.length}'),
                    _DiagRow(
                      'Push FCM Native',
                      AppConstants.enableFcmPush
                          ? 'Diaktifkan'
                          : 'Belum dikonfigurasi (mode notifikasi API)',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                text: 'Sinkronkan Ulang Semua Data',
                onPressed: () => app.loadDashboardData(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return ListTile(
      leading: Icon(icon, color: palette.primary),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w700, color: palette.ink),
      ),
      trailing: Icon(Icons.chevron_right_rounded, color: palette.muted),
      onTap: onTap,
    );
  }
}

class _PrefSwitch extends StatelessWidget {
  const _PrefSwitch({
    required this.title,
    required this.value,
    required this.disabled,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final bool disabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
      value: value,
      onChanged: disabled ? null : onChanged,
    );
  }
}

class _DiagRow extends StatelessWidget {
  const _DiagRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12.5, color: palette.muted)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: palette.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
