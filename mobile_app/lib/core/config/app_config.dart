/// Build-time configuration injected via `--dart-define`.
/// Supports dual Android flavors:
/// - `github`: Direct GitHub Release APK with GitHub Releases OTA self-update
/// - `playstore`: Google Play Store AAB with Play In-App Updates (no APK sideloading)
class AppConfig {
  AppConfig._();

  static const String distributionFlavor = String.fromEnvironment(
    'APP_FLAVOR',
    defaultValue: 'github',
  );

  static bool get isGitHubFlavor => distributionFlavor == 'github';
  static bool get isPlayStoreFlavor => distributionFlavor == 'playstore';

  static const String githubOwner = 'murmusuvash2-wq';
  static const String githubRepo = 'Bengali-Exam-Sathi';

  static const String privacyPolicyUrl =
      'https://bengali-exam-sathi-murmusuvash2-5896s-projects.vercel.app/privacy';

  static const String adminPanelUrl =
      'https://bengali-exam-sathi-murmusuvash2-5896s-projects.vercel.app';

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
