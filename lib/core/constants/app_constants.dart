class AppConstants {
  static const String appName = 'VetClinic.io';
  static const String appTagline = 'Kesehatan hewan, lebih dekat';
  static const String appVersion = 'Versi 1.0.0';

  static const String logoPath = 'assets/images/vetclinic-logo.webp';
  static const String mascotPath = 'assets/images/vetclinic-mascot.png';
  static const String referenceImagePath =
      'assets/images/vetclinic-reference.png';

  /// Override via `--dart-define=API_BASE_URL=https://api.example.com/api/v1`.
  /// Defaults to the Android emulator host loopback to local Laravel artisan serve (port 8001).
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8001/api/v1',
  );

  /// Opt-in flag when real Firebase/FCM config (`google-services.json`) is bundled.
  static const bool enableFcmPush = bool.fromEnvironment(
    'ENABLE_FCM',
    defaultValue: false,
  );

  static const Duration apiTimeout = Duration(seconds: 20);
  static const Duration queuePollingInterval = Duration(seconds: 15);
}
