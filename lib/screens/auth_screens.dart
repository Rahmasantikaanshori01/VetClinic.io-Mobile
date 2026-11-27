import 'package:flutter/material.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/theme_provider.dart';
import '../core/icons/vet_icons.dart';
import '../widgets/vet_logo.dart';
import '../widgets/custom_buttons.dart';
import '../widgets/custom_header.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoginSuccess;
  final VoidCallback onGoRegister;
  final VoidCallback onForgotPassword;
  final VoidCallback onBack;

  const LoginScreen({
    super.key,
    required this.onLoginSuccess,
    required this.onGoRegister,
    required this.onForgotPassword,
    required this.onBack,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController(text: 'rahma@email.com');
  final _passwordController = TextEditingController(text: 'password123');
  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _hasError = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() => _hasError = true);
      return;
    }
    widget.onLoginSuccess();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(
                title: '',
                onBack: widget.onBack,
              ),
              const SizedBox(height: 8),
              const VetLogo(),
              const SizedBox(height: 24),
              Text(
                'Masuk ke Akun Anda',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: palette.ink,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Akses seluruh kebutuhan kesehatan hewan kesayangan.',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: palette.muted,
                ),
              ),
              const SizedBox(height: 28),

              // Email Input
              Text(
                'Email',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: palette.ink,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: TextStyle(fontSize: 14, color: palette.ink),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: palette.surface,
                  hintText: 'nama@email.com',
                  hintStyle: TextStyle(color: palette.muted.withValues(alpha: 0.6)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: palette.muted.withValues(alpha: 0.2)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: palette.muted.withValues(alpha: 0.2)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: palette.primary, width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // Password Input
              Text(
                'Kata sandi',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: palette.ink,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                style: TextStyle(fontSize: 14, color: palette.ink),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: palette.surface,
                  hintText: 'Minimal 8 karakter',
                  hintStyle: TextStyle(color: palette.muted.withValues(alpha: 0.6)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  suffixIcon: IconButton(
                    icon: VetIcon(
                      name: _obscurePassword ? VetIconName.lock : VetIconName.spark,
                      size: 18,
                      color: palette.muted,
                    ),
                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: palette.muted.withValues(alpha: 0.2)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: palette.muted.withValues(alpha: 0.2)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: palette.primary, width: 1.5),
                  ),
                ),
              ),

              if (_hasError) ...[
                const SizedBox(height: 10),
                const Text(
                  'Periksa kembali email dan kata sandi Anda.',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFD32F2F),
                  ),
                ),
              ],

              const SizedBox(height: 14),
              // Remember Me & Forgot Password
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: Checkbox(
                          value: _rememberMe,
                          activeColor: palette.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                          onChanged: (val) => setState(() => _rememberMe = val ?? false),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Ingat saya',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: palette.ink,
                        ),
                      ),
                    ],
                  ),
                  GestureDetector(
                    onTap: widget.onForgotPassword,
                    child: Text(
                      'Lupa sandi?',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: palette.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              PrimaryButton(
                label: 'Masuk',
                onPressed: _submit,
              ),
              const SizedBox(height: 20),

              // Divider "atau"
              Row(
                children: [
                  Expanded(child: Divider(color: palette.muted.withValues(alpha: 0.2))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      'atau',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: palette.muted,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: palette.muted.withValues(alpha: 0.2))),
                ],
              ),
              const SizedBox(height: 20),

              GoogleButton(
                onPressed: widget.onLoginSuccess,
              ),
              const SizedBox(height: 28),

              // Switch to Register
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Belum punya akun? ',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: palette.muted,
                      ),
                    ),
                    GestureDetector(
                      onTap: widget.onGoRegister,
                      child: Text(
                        'Daftar sekarang',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: palette.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  final VoidCallback onRegisterSuccess;
  final VoidCallback onGoLogin;
  final VoidCallback onBack;

  const RegisterScreen({
    super.key,
    required this.onRegisterSuccess,
    required this.onGoLogin,
    required this.onBack,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController(text: 'Rahma Santika');
  final _emailController = TextEditingController(text: 'rahma@email.com');
  final _phoneController = TextEditingController(text: '0812 3456 7890');
  final _passwordController = TextEditingController(text: 'password123');
  final _confirmPasswordController = TextEditingController(text: 'password123');
  bool _termsAgreed = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(title: '', onBack: widget.onBack),
              const SizedBox(height: 8),
              const VetLogo(),
              const SizedBox(height: 20),
              Text(
                'Buat Akun Baru',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: palette.ink,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Mulai kelola kesehatan hewan kesayanganmu.',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: palette.muted,
                ),
              ),
              const SizedBox(height: 24),

              _buildField(label: 'Nama lengkap', controller: _nameController, hint: 'Rahma Santika', palette: palette),
              _buildField(label: 'Email', controller: _emailController, hint: 'nama@email.com', palette: palette, keyboardType: TextInputType.emailAddress),
              _buildField(label: 'Nomor telepon', controller: _phoneController, hint: '08xx xxxx xxxx', palette: palette, keyboardType: TextInputType.phone),
              _buildField(label: 'Kata sandi', controller: _passwordController, hint: 'Minimal 8 karakter', palette: palette, isPassword: true),
              _buildField(label: 'Konfirmasi kata sandi', controller: _confirmPasswordController, hint: 'Ulangi kata sandi', palette: palette, isPassword: true),

              Row(
                children: [
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: Checkbox(
                      value: _termsAgreed,
                      activeColor: palette.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      onChanged: (val) => setState(() => _termsAgreed = val ?? false),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Saya menyetujui Syarat & Kebijakan Privasi',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: palette.ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),

              PrimaryButton(
                label: 'Daftar Sekarang',
                onPressed: widget.onRegisterSuccess,
              ),
              const SizedBox(height: 18),

              Row(
                children: [
                  Expanded(child: Divider(color: palette.muted.withValues(alpha: 0.2))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      'atau',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: palette.muted,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: palette.muted.withValues(alpha: 0.2))),
                ],
              ),
              const SizedBox(height: 18),

              GoogleButton(onPressed: widget.onRegisterSuccess),
              const SizedBox(height: 24),

              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Sudah punya akun? ',
                      style: TextStyle(fontSize: 13.5, color: palette.muted),
                    ),
                    GestureDetector(
                      onTap: widget.onGoLogin,
                      child: Text(
                        'Masuk',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: palette.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required VetThemePalette palette,
    bool isPassword = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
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
          const SizedBox(height: 6),
          TextField(
            controller: controller,
            obscureText: isPassword,
            keyboardType: keyboardType,
            style: TextStyle(fontSize: 14, color: palette.ink),
            decoration: InputDecoration(
              filled: true,
              fillColor: palette.surface,
              hintText: hint,
              hintStyle: TextStyle(color: palette.muted.withValues(alpha: 0.6)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: palette.muted.withValues(alpha: 0.2)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: palette.muted.withValues(alpha: 0.2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: palette.primary, width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ForgotPasswordScreen extends StatefulWidget {
  final VoidCallback onSentEmail;
  final VoidCallback onBack;

  const ForgotPasswordScreen({
    super.key,
    required this.onSentEmail,
    required this.onBack,
  });

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController(text: 'rahma@email.com');
  bool _sent = false;

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    if (_sent) {
      return Scaffold(
        backgroundColor: palette.bg,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: palette.primary.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: VetIcon(
                      name: VetIconName.send,
                      size: 34,
                      color: palette.primary,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Image.asset(
                  AppConstants.mascotPath,
                  width: 130,
                  height: 130,
                  fit: BoxFit.contain,
                ),
                const SizedBox(height: 20),
                Text(
                  'Periksa email Anda',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: palette.ink,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Tautan untuk mengatur ulang kata sandi telah dikirim ke rahma@email.com.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: palette.muted,
                  ),
                ),
                const SizedBox(height: 32),
                PrimaryButton(
                  label: 'Buka Form Reset',
                  onPressed: widget.onSentEmail,
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => setState(() => _sent = false),
                  child: Text(
                    'Kirim ulang email',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: palette.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(title: '', onBack: widget.onBack),
              const SizedBox(height: 16),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: VetIcon(
                    name: VetIconName.lock,
                    size: 28,
                    color: palette.primary,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Lupa Kata Sandi?',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: palette.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Masukkan email akun Anda dan kami akan mengirim tautan pemulihan.',
                style: TextStyle(
                  fontSize: 14,
                  color: palette.muted,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Email',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: palette.ink,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: TextStyle(fontSize: 14, color: palette.ink),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: palette.surface,
                  hintText: 'nama@email.com',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: palette.muted.withValues(alpha: 0.2)),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Kirim Tautan Pemulihan',
                onPressed: () => setState(() => _sent = true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ResetPasswordScreen extends StatefulWidget {
  final VoidCallback onResetSuccess;
  final VoidCallback onBack;

  const ResetPasswordScreen({
    super.key,
    required this.onResetSuccess,
    required this.onBack,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomHeader(title: '', onBack: widget.onBack),
              const SizedBox(height: 16),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: VetIcon(name: VetIconName.lock, size: 28, color: palette.primary),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Buat Kata Sandi Baru',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: palette.ink),
              ),
              const SizedBox(height: 8),
              Text(
                'Gunakan minimal 8 karakter dengan kombinasi huruf dan angka.',
                style: TextStyle(fontSize: 14, color: palette.muted),
              ),
              const SizedBox(height: 28),
              Text('Kata sandi baru', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: palette.ink)),
              const SizedBox(height: 6),
              TextField(
                controller: _newPassController,
                obscureText: true,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: palette.surface,
                  hintText: 'Minimal 8 karakter',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 16),
              Text('Konfirmasi kata sandi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: palette.ink)),
              const SizedBox(height: 6),
              TextField(
                controller: _confirmPassController,
                obscureText: true,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: palette.surface,
                  hintText: 'Ulangi kata sandi',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Simpan Kata Sandi',
                onPressed: widget.onResetSuccess,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AuthSuccessScreen extends StatelessWidget {
  final VoidCallback onContinue;

  const AuthSuccessScreen({super.key, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);

    return Scaffold(
      backgroundColor: palette.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: VetIcon(
                    name: VetIconName.check,
                    size: 40,
                    color: palette.primary,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Image.asset(
                AppConstants.mascotPath,
                width: 140,
                height: 140,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 24),
              Text(
                'Berhasil!',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: palette.ink,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Akun dan kata sandi Anda sudah siap digunakan.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: palette.muted,
                ),
              ),
              const SizedBox(height: 36),
              PrimaryButton(
                label: 'Masuk ke Beranda',
                onPressed: onContinue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

