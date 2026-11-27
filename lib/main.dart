import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme/theme_provider.dart';
import 'widgets/custom_bottom_nav.dart';
import 'screens/splash_welcome_screens.dart';
import 'screens/auth_screens.dart';
import 'screens/home_screen.dart';
import 'screens/clinics_screens.dart';
import 'screens/booking_screens.dart';
import 'screens/queue_screen.dart';
import 'screens/pets_screens.dart';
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
  const VetClinicApp({super.key});

  @override
  State<VetClinicApp> createState() => _VetClinicAppState();
}

class _VetClinicAppState extends State<VetClinicApp> {
  final ThemeProvider _themeProvider = ThemeProvider();

  @override
  void dispose() {
    _themeProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      notifier: _themeProvider,
      child: ListenableBuilder(
        listenable: _themeProvider,
        builder: (context, _) {
          return MaterialApp(
            title: 'VetClinic.io',
            debugShowCheckedModeBanner: false,
            theme: _themeProvider.themeData,
            home: const VetMainNavigation(),
          );
        },
      ),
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

  void _navigate(String screen) {
    setState(() {
      _currentScreen = screen;
    });
  }

  static const List<String> _primaryScreens = [
    'home',
    'history',
    'ai',
    'profile',
  ];

  Widget _buildScreen(String screen) {
    switch (screen) {
      case 'splash':
        return SplashScreen(
          onFinish: () => _navigate('welcome'),
        );
      case 'welcome':
        return WelcomeScreen(
          onLogin: () => _navigate('login'),
          onRegister: () => _navigate('register'),
        );
      case 'login':
        return LoginScreen(
          onLoginSuccess: () => _navigate('home'),
          onGoRegister: () => _navigate('register'),
          onForgotPassword: () => _navigate('forgot'),
          onBack: () => _navigate('welcome'),
        );
      case 'register':
        return RegisterScreen(
          onRegisterSuccess: () => _navigate('authSuccess'),
          onGoLogin: () => _navigate('login'),
          onBack: () => _navigate('welcome'),
        );
      case 'forgot':
        return ForgotPasswordScreen(
          onSentEmail: () => _navigate('reset'),
          onBack: () => _navigate('login'),
        );
      case 'reset':
        return ResetPasswordScreen(
          onResetSuccess: () => _navigate('authSuccess'),
          onBack: () => _navigate('login'),
        );
      case 'authSuccess':
        return AuthSuccessScreen(
          onContinue: () => _navigate('home'),
        );
      case 'home':
        return HomeScreen(onNavigate: _navigate);
      case 'pets':
        return PetsListScreen(onNavigate: _navigate);
      case 'pet':
        return PetDetailScreen(onNavigate: _navigate);
      case 'petForm':
        return PetFormScreen(onNavigate: _navigate);
      case 'clinics':
        return ClinicsScreen(onNavigate: _navigate);
      case 'clinic':
        return ClinicDetailScreen(onNavigate: _navigate);
      case 'booking':
        return BookingScreen(onNavigate: _navigate);
      case 'bookingDetail':
        return BookingDetailScreen(onNavigate: _navigate);
      case 'history':
        return HistoryScreen(onNavigate: _navigate);
      case 'queue':
        return QueueScreen(onNavigate: _navigate);
      case 'medical':
        return MedicalScreen(onNavigate: _navigate);
      case 'record':
        return MedicalDetailScreen(onNavigate: _navigate);
      case 'vaccines':
        return VaccinesScreen(onNavigate: _navigate);
      case 'prescriptions':
        return PrescriptionsScreen(onNavigate: _navigate);
      case 'followups':
      case 'treatments':
        return FollowUpsScreen(onNavigate: _navigate);
      case 'payments':
        return PaymentsScreen(onNavigate: _navigate);
      case 'payment':
        return PaymentCheckoutScreen(onNavigate: _navigate);
      case 'paymentSuccess':
        return PaymentResultScreen(onNavigate: _navigate);
      case 'receipt':
        return ReceiptScreen(onNavigate: _navigate);
      case 'notifications':
        return NotificationsScreen(onNavigate: _navigate);
      case 'notificationDetail':
        return NotificationDetailScreen(onNavigate: _navigate);
      case 'ai':
        return AIChatScreen(onNavigate: _navigate);
      case 'aiHistory':
        return AIHistoryScreen(onNavigate: _navigate);
      case 'aiSettings':
        return AISettingsScreen(onNavigate: _navigate);
      case 'profile':
        return ProfileScreen(onNavigate: _navigate);
      case 'profileEdit':
        return ProfileEditScreen(onNavigate: _navigate);
      case 'settings':
        return SettingsScreen(onNavigate: _navigate);
      case 'themes':
        return ThemesScreen(onNavigate: _navigate);
      case 'privacy':
        return PrivacyScreen(onNavigate: _navigate);
      case 'notificationSettings':
        return PreferenceScreen(
          type: 'notifications',
          onNavigate: _navigate,
        );
      case 'security':
        return PreferenceScreen(
          type: 'security',
          onNavigate: _navigate,
        );
      case 'help':
        return PreferenceScreen(
          type: 'help',
          onNavigate: _navigate,
        );
      case 'states':
        return UIStatesScreen(onNavigate: _navigate);
      default:
        return HomeScreen(onNavigate: _navigate);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = ThemeScope.of(context);
    final showBottomNav = _primaryScreens.contains(_currentScreen);

    return Scaffold(
      backgroundColor: palette.bg,
      body: _buildScreen(_currentScreen),
      bottomNavigationBar: showBottomNav
          ? CustomBottomNav(
              currentScreen: _currentScreen,
              onNavigate: _navigate,
            )
          : null,
    );
  }
}
