import 'package:flutter/material.dart';

import '../core/network/api_client.dart';
import '../core/theme/theme_provider.dart';
import '../state/app_controller.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_header.dart';
import '../widgets/vet_logo.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
    required this.onLoginSuccess,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;
  final VoidCallback onLoginSuccess;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _twoFactorController = TextEditingController();

  bool _showPassword = false;
  bool _needsTwoFactor = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _twoFactorController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _errorMessage = 'Email dan kata sandi wajib diisi.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      await AppStateScope.of(context).login(
        email: email,
        password: password,
        twoFactorCode: _needsTwoFactor ? _twoFactorController.text.trim() : null,
      );
      if (!mounted) return;
      widget.onLoginSuccess();
    } on ApiException catch (e) {
      if (!mounted) return;
      final msg = e.displayMessage;
      final mentions2Fa = msg.toLowerCase().contains('2fa') ||
          msg.toLowerCase().contains('otp') ||
          e.fieldErrors.containsKey('two_factor_code');
      setState(() {
        if (mentions2Fa) _needsTwoFactor = true;
        _errorMessage = msg;
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    onPressed: widget.onBack,
                  ),
                  const VetLogo(compact: true),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                'Selamat datang kembali',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  color: palette.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Masuk dengan akun Pet Owner untuk mengakses jadwal dan riwayat hewanmu',
                style: TextStyle(
                  fontSize: 13.5,
                  color: palette.muted,
                ),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 16),
                _InlineErrorBanner(message: _errorMessage!),
              ],
              const SizedBox(height: 22),
              _AuthTextField(
                controller: _emailController,
                label: 'Email',
                hint: 'nama@email.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),
              _AuthTextField(
                controller: _passwordController,
                label: 'Kata sandi',
                hint: 'Masukkan kata sandi',
                icon: Icons.lock_outline_rounded,
                obscureText: !_showPassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _showPassword ? Icons.visibility_off : Icons.visibility,
                    color: palette.muted,
                    size: 19,
                  ),
                  onPressed: () =>
                      setState(() => _showPassword = !_showPassword),
                ),
              ),
              if (_needsTwoFactor) ...[
                const SizedBox(height: 14),
                _AuthTextField(
                  controller: _twoFactorController,
                  label: 'Kode Verifikasi 2FA (OTP)',
                  hint: 'Masukkan kode OTP 6 digit',
                  icon: Icons.security_rounded,
                  keyboardType: TextInputType.number,
                ),
              ],
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () => widget.onNavigate('forgot'),
                  child: Text(
                    'Lupa kata sandi?',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: palette.primary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              PrimaryButton(
                text: _isSubmitting ? 'Memproses...' : 'Masuk',
                isLoading: _isSubmitting,
                onPressed: _isSubmitting ? null : _submit,
              ),
              const SizedBox(height: 24),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Belum punya akun? ',
                      style: TextStyle(fontSize: 13, color: palette.muted),
                    ),
                    GestureDetector(
                      onTap: () => widget.onNavigate('register'),
                      child: Text(
                        'Daftar Sekarang',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: palette.primary,
                        ),
                      ),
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

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();
  bool _agreeTerms = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _passCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final phone = _phoneCtrl.text.trim();
    final password = _passCtrl.text;
    final confirm = _confirmPassCtrl.text;

    if (name.isEmpty || email.isEmpty || phone.isEmpty || password.isEmpty) {
      setState(() => _errorMessage =
          'Nama lengkap, email, nomor WhatsApp/HP, dan kata sandi wajib diisi.');
      return;
    }
    if (password.length < 8) {
      setState(() => _errorMessage = 'Kata sandi minimal 8 karakter.');
      return;
    }
    if (password != confirm) {
      setState(() => _errorMessage = 'Konfirmasi kata sandi tidak cocok.');
      return;
    }
    if (!_agreeTerms) {
      setState(() => _errorMessage =
          'Setujui Syarat & Ketentuan terlebih dahulu untuk mendaftar.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final res = await AppStateScope.of(context).register(
        name: name,
        email: email,
        phone: phone,
        address: _addressCtrl.text.trim(),
        password: password,
        passwordConfirmation: confirm,
      );
      if (!mounted) return;
      if (res.pendingWalkinClaim) {
        await _showWalkinClaimDialog(context);
      }
      if (!mounted) return;
      widget.onNavigate('home');
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.displayMessage);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _showWalkinClaimDialog(BuildContext context) async {
    final codeCtrl = TextEditingController();
    String? dialogError;
    bool claiming = false;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Verifikasi Profil Walk-In'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Email Anda cocok dengan riwayat pasien walk-in di klinik. Masukkan kode verifikasi 6 digit dari email untuk menautkan data hewan secara aman.',
                style: TextStyle(fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: codeCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Kode Verifikasi',
                  hintText: 'Contoh: 123456',
                  border: OutlineInputBorder(),
                ),
              ),
              if (dialogError != null) ...[
                const SizedBox(height: 8),
                Text(
                  dialogError!,
                  style: const TextStyle(color: Colors.red, fontSize: 12),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: claiming ? null : () => Navigator.of(ctx).pop(),
              child: const Text('Nanti Saja'),
            ),
            ElevatedButton(
              onPressed: claiming
                  ? null
                  : () async {
                      final code = codeCtrl.text.trim();
                      if (code.isEmpty) {
                        setDialogState(
                            () => dialogError = 'Masukkan kode verifikasi.');
                        return;
                      }
                      setDialogState(() {
                        claiming = true;
                        dialogError = null;
                      });
                      try {
                        await AppStateScope.of(context)
                            .claimWalkinProfile(code);
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      } on ApiException catch (e) {
                        setDialogState(() {
                          claiming = false;
                          dialogError = e.displayMessage;
                        });
                      }
                    },
              child: Text(claiming ? 'Memverifikasi...' : 'Klaim Profil'),
            ),
          ],
        ),
      ),
    );
    codeCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(
                title: 'Buat Akun Baru',
                onBack: widget.onBack,
                action: const VetLogo(compact: true),
              ),
              const SizedBox(height: 12),
              Text(
                'Daftar akun Pet Owner untuk booking klinik, melihat RME, dan memantau antrean.',
                style: TextStyle(fontSize: 13.5, color: palette.muted),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                _InlineErrorBanner(message: _errorMessage!),
              ],
              const SizedBox(height: 18),
              _AuthTextField(
                controller: _nameCtrl,
                label: 'Nama lengkap',
                hint: 'Nama lengkap pemilik hewan',
                icon: Icons.person_outline_rounded,
              ),
              const SizedBox(height: 14),
              _AuthTextField(
                controller: _emailCtrl,
                label: 'Email',
                hint: 'nama@email.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),
              _AuthTextField(
                controller: _phoneCtrl,
                label: 'Nomor HP / WhatsApp',
                hint: '0812-3456-7890',
                icon: Icons.phone_android_rounded,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 14),
              _AuthTextField(
                controller: _addressCtrl,
                label: 'Alamat (opsional)',
                hint: 'Alamat lengkap tempat tinggal',
                icon: Icons.location_on_outlined,
              ),
              const SizedBox(height: 14),
              _AuthTextField(
                controller: _passCtrl,
                label: 'Kata sandi',
                hint: 'Minimal 8 karakter',
                icon: Icons.lock_outline_rounded,
                obscureText: true,
              ),
              const SizedBox(height: 14),
              _AuthTextField(
                controller: _confirmPassCtrl,
                label: 'Konfirmasi kata sandi',
                hint: 'Ulangi kata sandi',
                icon: Icons.lock_reset_rounded,
                obscureText: true,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Checkbox(
                    value: _agreeTerms,
                    activeColor: palette.primary,
                    onChanged: (v) =>
                        setState(() => _agreeTerms = v ?? false),
                  ),
                  Expanded(
                    child: Text(
                      'Saya menyetujui Syarat & Ketentuan serta Kebijakan Privasi VetClinic.io.',
                      style: TextStyle(fontSize: 12, color: palette.muted),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              PrimaryButton(
                text: _isSubmitting ? 'Mendaftarkan...' : 'Daftar Sekarang',
                isLoading: _isSubmitting,
                onPressed: _isSubmitting ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      setState(() => _errorMessage = 'Masukkan alamat email akun Anda.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final app = AppStateScope.of(context);
      final msg = await app.authRepo.forgotPassword(email);
      app.pendingResetEmail = email;
      app.authenticatedPasswordChangeMode = false;
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      widget.onNavigate('reset');
    } on ApiException catch (e) {
      if (mounted) setState(() => _errorMessage = e.displayMessage);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(title: 'Lupa Kata Sandi', onBack: widget.onBack),
              const SizedBox(height: 16),
              Text(
                'Masukkan alamat email yang terdaftar untuk menerima kode token reset kata sandi.',
                style: TextStyle(fontSize: 13.5, color: palette.muted),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                _InlineErrorBanner(message: _errorMessage!),
              ],
              const SizedBox(height: 24),
              _AuthTextField(
                controller: _emailCtrl,
                label: 'Email',
                hint: 'nama@email.com',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                text: _isSubmitting ? 'Mengirim...' : 'Kirim Kode Reset',
                isLoading: _isSubmitting,
                onPressed: _isSubmitting ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    super.key,
    required this.onBack,
    required this.onNavigate,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onNavigate;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _emailCtrl = TextEditingController();
  final _tokenCtrl = TextEditingController();
  final _currentPasswordCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _initDone = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initDone) {
      _initDone = true;
      final app = AppStateScope.of(context);
      if (app.pendingResetEmail != null && app.pendingResetEmail!.isNotEmpty) {
        _emailCtrl.text = app.pendingResetEmail!;
      }
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _tokenCtrl.dispose();
    _currentPasswordCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final app = AppStateScope.of(context);
    final isAuthenticatedChange =
        app.authenticatedPasswordChangeMode && app.isAuthenticated;
    final newPass = _passCtrl.text;
    final confirm = _confirmCtrl.text;

    if (newPass.length < 8) {
      setState(() => _errorMessage = 'Kata sandi baru minimal 8 karakter.');
      return;
    }
    if (newPass != confirm) {
      setState(() => _errorMessage = 'Konfirmasi kata sandi tidak cocok.');
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      if (isAuthenticatedChange) {
        final currentPass = _currentPasswordCtrl.text;
        if (currentPass.isEmpty) {
          setState(() {
            _isSubmitting = false;
            _errorMessage = 'Kata sandi saat ini wajib diisi.';
          });
          return;
        }
        final msg = await app.authRepo.changePassword(
          currentPassword: currentPass,
          newPassword: newPass,
          newPasswordConfirmation: confirm,
        );
        app.authenticatedPasswordChangeMode = false;
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
        widget.onBack();
      } else {
        final email = _emailCtrl.text.trim();
        final token = _tokenCtrl.text.trim();
        if (email.isEmpty || token.isEmpty) {
          setState(() {
            _isSubmitting = false;
            _errorMessage = 'Email dan token reset wajib diisi.';
          });
          return;
        }
        final msg = await app.authRepo.resetPassword(
          email: email,
          token: token,
          password: newPass,
          passwordConfirmation: confirm,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
        widget.onNavigate('auth-success');
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => _errorMessage = e.displayMessage);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final app = AppStateScope.of(context);
    final isAuthenticatedChange =
        app.authenticatedPasswordChangeMode && app.isAuthenticated;

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(
                title: isAuthenticatedChange
                    ? 'Ubah Kata Sandi'
                    : 'Buat Kata Sandi Baru',
                onBack: widget.onBack,
              ),
              const SizedBox(height: 16),
              Text(
                isAuthenticatedChange
                    ? 'Masukkan kata sandi saat ini serta kata sandi baru minimal 8 karakter.'
                    : 'Masukkan email, token reset dari email, dan kata sandi baru Anda.',
                style: TextStyle(fontSize: 13.5, color: palette.muted),
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 14),
                _InlineErrorBanner(message: _errorMessage!),
              ],
              const SizedBox(height: 22),
              if (isAuthenticatedChange)
                _AuthTextField(
                  controller: _currentPasswordCtrl,
                  label: 'Kata sandi saat ini',
                  hint: 'Masukkan kata sandi saat ini',
                  icon: Icons.lock_clock_outlined,
                  obscureText: true,
                )
              else ...[
                _AuthTextField(
                  controller: _emailCtrl,
                  label: 'Email',
                  hint: 'nama@email.com',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 14),
                _AuthTextField(
                  controller: _tokenCtrl,
                  label: 'Token Reset',
                  hint: 'Tempel token dari email reset',
                  icon: Icons.vpn_key_outlined,
                ),
              ],
              const SizedBox(height: 14),
              _AuthTextField(
                controller: _passCtrl,
                label: 'Kata sandi baru',
                hint: 'Minimal 8 karakter',
                icon: Icons.lock_outline_rounded,
                obscureText: true,
              ),
              const SizedBox(height: 14),
              _AuthTextField(
                controller: _confirmCtrl,
                label: 'Konfirmasi kata sandi baru',
                hint: 'Ulangi kata sandi baru',
                icon: Icons.lock_reset_rounded,
                obscureText: true,
              ),
              const SizedBox(height: 26),
              PrimaryButton(
                text: _isSubmitting ? 'Menyimpan...' : 'Simpan Kata Sandi',
                isLoading: _isSubmitting,
                onPressed: _isSubmitting ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthSuccessScreen extends StatelessWidget {
  const AuthSuccessScreen({super.key, required this.onNavigate});

  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    color: palette.sage,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle_outline_rounded,
                    size: 40,
                    color: palette.primary,
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  'Berhasil!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: palette.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Kata sandi Anda telah diperbarui. Silakan masuk menggunakan kata sandi baru.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.5,
                    color: palette.muted,
                  ),
                ),
                const SizedBox(height: 28),
                PrimaryButton(
                  text: 'Kembali ke Halaman Masuk',
                  onPressed: () => onNavigate('login'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InlineErrorBanner extends StatelessWidget {
  const _InlineErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final isDark = palette.id == 'dark';
    final bg = isDark ? const Color(0xFF42262A) : const Color(0xFFFDF0EE);
    final border = isDark ? const Color(0xFF8C4851) : const Color(0xFFF0C7BE);
    final fg = isDark ? const Color(0xFFFFD6D9) : const Color(0xFF8E3B2E);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline_rounded, size: 18, color: fg),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthTextField extends StatelessWidget {
  const _AuthTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.keyboardType,
    this.suffixIcon,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: palette.ink,
          ),
        ),
        const SizedBox(height: 7),
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: palette.muted.withValues(alpha: 0.2),
              width: 1.5,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, size: 19, color: palette.muted),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscureText,
                  keyboardType: keyboardType,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: palette.ink,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(
                      color: palette.muted.withValues(alpha: 0.6),
                      fontWeight: FontWeight.w500,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              if (suffixIcon != null) suffixIcon!,
            ],
          ),
        ),
      ],
    );
  }
}
