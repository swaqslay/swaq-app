class AppConstants {
  AppConstants._();

  // ── Backend URL ──
  // Pass via: --dart-define=BASE_URL=https://your-url.com/api/v1
  // Falls back to localhost for Android emulator if not provided.
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://swaq-backend.vercel.app/api/v1',
  );

  static const int connectTimeoutSecs = 15;
  static const int receiveTimeoutSecs = 60;

  static const int freeDailyScans = 3;

  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String onboardingKey = 'onboarding_done';
}
