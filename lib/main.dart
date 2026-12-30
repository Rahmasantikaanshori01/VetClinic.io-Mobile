import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/theme/theme_provider.dart';
import 'state/app_controller.dart';
import 'widgets/custom_bottom_nav.dart';

import 'screens/splash_welcome_screens.dart';
import 'screens/auth_screens.dart';
import 'screens/home_screen.dart';
import 'screens/pets_screens.dart';
import 'screens/clinics_screens.dart';
import 'screens/booking_screens.dart';
import 'screens/queue_screen.dart';
import 'screens/history_screen.dart';
import 'screens/medical_screens.dart';
import 'screens/payments_screens.dart';
import 'screens/notifications_screens.dart';
import 'screens/ai_screens.dart';
import 'screens/profile_screens.dart';
import 'screens/settings_screens.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const VetClinicApp());
}

class VetClinicApp extends StatefulWidget {
  const VetClinicApp({super.key, this.controller});

  /// Optional pre-configured [AppController] for automated integration testing.
  final AppController? controller;

  @override
  State<VetClinicApp> createState() => _VetClinicAppState();
}

class _VetClinicAppState extends State<VetClinicApp> {
  final ThemeProvider _themeProvider = ThemeProvider();
  late final AppController _appController;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _appController = widget.controller ?? AppController();
    _appController.bindCallbacks(
      onThemeSynced: (themeId) {
        if (mounted) {
          _themeProvider.setTheme(themeId);
        }
      },
    );
  }

  @override
  void dispose() {
    if (_ownsController) {
      _appController.dispose();
    }
    _themeProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _themeProvider,
      builder: (context, _) {
        final palette = _themeProvider.palette;
        return AppStateScope(
          controller: _appController,
          child: ThemeScope(
            notifier: _themeProvider,
            child: MaterialApp(
              title: 'VetClinic.io',
              debugShowCheckedModeBanner: false,
              theme: AppThemes.buildThemeData(palette),
              home: const VetMainNavigation(),
            ),
          ),
        );
      },
    );
  }
}

class VetMainNavigation extends StatefulWidget {
  const VetMainNavigation({super.key});

  @override
  State<VetMainNavigation> createState() => _VetMainNavigationState();
}

class _VetMainNavigationState extends State<VetMainNavigation> {
  String _currentScreen = 'splash';
  final List<String> _history = [];

  static const _primaryScreens = ['home', 'history', 'ai', 'profile'];
  static const _publicScreens = {
    'splash',
    'welcome',
    'login',
    'register',
    'forgot',
    'reset',
    'auth-success',
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = AppStateScope.of(context);
    app.bindCallbacks(
      onSessionExpired: _handleSessionExpired,
      onThemeSynced: (themeId) =>
          ThemeScope.controllerOf(context).setTheme(themeId),
    );
  }

  void _handleSessionExpired() {
    if (!mounted) return;
    if (!_publicScreens.contains(_currentScreen)) {
      setState(() {
        _history.clear();
        _currentScreen = 'login';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesi login Anda berakhir. Silakan masuk kembali.'),
        ),
      );
    }
  }

  void _navigateTo(String screen) {
    final app = AppStateScope.of(context);
    // Auth guard: prevent unauthenticated access to protected routes except password reset inside login flow.
    if (!_publicScreens.contains(screen) && !app.isAuthenticated) {
      setState(() {
        _history.clear();
        _currentScreen = 'login';
      });
      return;
    }

    if (screen == _currentScreen) return;
    setState(() {
      if (!_primaryScreens.contains(_currentScreen) ||
          !_primaryScreens.contains(screen)) {
        _history.add(_currentScreen);
      } else {
        _history.clear();
      }
      _currentScreen = screen;
    });
  }

  void _goBack() {
    setState(() {
      if (_history.isNotEmpty) {
        _currentScreen = _history.removeLast();
      } else if (AppStateScope.of(context).isAuthenticated) {
        _currentScreen = 'home';
      } else {
        _currentScreen = 'welcome';
      }
    });
  }

  void _switchTab(String tabScreen) {
    setState(() {
      _history.clear();
      _currentScreen = tabScreen;
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final showBottomNav = _primaryScreens.contains(_currentScreen);

    return PopScope(
      canPop: _currentScreen == 'welcome' ||
          _currentScreen == 'home' ||
          _currentScreen == 'splash',
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _goBack();
        }
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: palette.id == 'dark'
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: Scaffold(
          backgroundColor: palette.bg,
          body: Stack(
            children: [
              Positioned.fill(
                child: _buildScreen(_currentScreen),
              ),
              if (showBottomNav)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: CustomBottomNav(
                    currentScreen: _currentScreen,
                    onNavigate: _switchTab,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScreen(String screen) {
    switch (screen) {
      case 'splash':
        return SplashScreen(
          onFinish: (authenticated) {
            setState(() {
              _history.clear();
              _currentScreen = authenticated ? 'home' : 'welcome';
            });
          },
        );
      case 'welcome':
        return WelcomeScreen(
          onNavigate: _navigateTo,
        );
      case 'login':
        return LoginScreen(
          onBack: () => _navigateTo('welcome'),
          onNavigate: _navigateTo,
          onLoginSuccess: () {
            setState(() {
              _history.clear();
              _currentScreen = 'home';
            });
          },
        );
      case 'register':
        return RegisterScreen(
          onBack: _goBack,
          onNavigate: _navigateTo,
        );
      case 'forgot':
        return ForgotPasswordScreen(
          onBack: _goBack,
          onNavigate: _navigateTo,
        );
      case 'reset':
        return ResetPasswordScreen(
          onBack: _goBack,
          onNavigate: _navigateTo,
        );
      case 'auth-success':
        return AuthSuccessScreen(
          onNavigate: (target) {
            setState(() {
              _history.clear();
              _currentScreen = target;
            });
          },
        );
      case 'home':
        return HomeScreen(onNavigate: _navigateTo);
      case 'pets':
        return PetsListScreen(onBack: _goBack, onNavigate: _navigateTo);
      case 'pet-detail':
        return PetDetailScreen(onBack: _goBack, onNavigate: _navigateTo);
      case 'pet-form':
        return PetFormScreen(onBack: _goBack, onNavigate: _navigateTo);
      case 'clinics':
        return ClinicsScreen(onBack: _goBack, onNavigate: _navigateTo);
      case 'clinic-detail':
        return ClinicDetailScreen(onBack: _goBack, onNavigate: _navigateTo);
      case 'booking':
        return BookingScreen(onBack: _goBack, onNavigate: _navigateTo);
      case 'booking-detail':
        return BookingDetailScreen(onBack: _goBack, onNavigate: _navigateTo);
      case 'queue':
        return QueueScreen(onBack: _goBack, onNavigate: _navigateTo);
      case 'history':
        return HistoryScreen(onNavigate: _navigateTo);
      case 'medical':
        return MedicalScreen(onBack: _goBack, onNavigate: _navigateTo);
      case 'medical-detail':
        return MedicalDetailScreen(onBack: _goBack, onNavigate: _navigateTo);
      case 'vaccines':
        return VaccinesScreen(onBack: _goBack, onNavigate: _navigateTo);
      case 'prescriptions':
        return PrescriptionsScreen(onBack: _goBack, onNavigate: _navigateTo);
      case 'followups':
        return FollowUpsScreen(onBack: _goBack, onNavigate: _navigateTo);
      case 'payments':
        return PaymentsScreen(onBack: _goBack, onNavigate: _navigateTo);
      case 'payment-checkout':
        return PaymentCheckoutScreen(onBack: _goBack, onNavigate: _navigateTo);
      case 'payment-result':
        return PaymentResultScreen(onNavigate: _navigateTo);
      case 'receipt':
        return ReceiptScreen(onBack: _goBack);
      case 'notifications':
        return NotificationsScreen(onBack: _goBack, onNavigate: _navigateTo);
      case 'notif-detail':
        return NotificationDetailScreen(
            onBack: _goBack, onNavigate: _navigateTo);
      case 'ai':
        return AIChatScreen(onNavigate: _navigateTo);
      case 'ai-history':
        return AIHistoryScreen(onBack: _goBack, onNavigate: _navigateTo);
      case 'ai-settings':
        return AISettingsScreen(onBack: _goBack);
      case 'profile':
        return ProfileScreen(onNavigate: _navigateTo);
      case 'profile-edit':
        return ProfileEditScreen(onBack: _goBack);
      case 'settings':
        return SettingsScreen(onBack: _goBack, onNavigate: _navigateTo);
      case 'themes':
        return ThemesScreen(onBack: _goBack);
      case 'help':
        return PreferenceScreen(type: 'help', onBack: _goBack);
      case 'security':
        return PreferenceScreen(
          type: 'security',
          onBack: _goBack,
          onNavigate: _navigateTo,
        );
      case 'notif-settings':
        return PreferenceScreen(type: 'notifications', onBack: _goBack);
      case 'privacy':
        return PrivacyScreen(onBack: _goBack);
      case 'states':
        return UIStatesScreen(onBack: _goBack);
      default:
        return HomeScreen(onNavigate: _navigateTo);
    }
  }
}
