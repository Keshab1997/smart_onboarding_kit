import 'package:shared_preferences/shared_preferences.dart';

/// Persists onboarding completion and the last seen app version for
/// [WhatsNewSheet].
class OnboardingController {
  OnboardingController({
    this.storagePrefix = 'smart_onboarding_kit',
  });

  final String storagePrefix;

  String get _completedKey => '${storagePrefix}_completed';
  String get _lastVersionKey => '${storagePrefix}_last_whats_new_version';

  Future<bool> hasCompletedOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_completedKey) ?? false;
  }

  Future<void> markOnboardingCompleted({String? initialVersion}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_completedKey, true);
    if (initialVersion != null && initialVersion.isNotEmpty) {
      await prefs.setString(_lastVersionKey, initialVersion);
    }
  }

  Future<void> resetOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_completedKey);
    await prefs.remove(_lastVersionKey);
  }

  /// Returns `true` when [currentVersion] differs from the last seen version.
  ///
  /// When [skipOnFirstInstall] is `true` (default), brand-new installs record
  /// [currentVersion] silently and return `false` so users aren't immediately
  /// shown a "What's New" sheet on day one.
  Future<bool> shouldShowWhatsNew(
    String currentVersion, {
    bool skipOnFirstInstall = true,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_lastVersionKey);
    if (saved == null) {
      if (skipOnFirstInstall) {
        await prefs.setString(_lastVersionKey, currentVersion);
        return false;
      }
      return true;
    }
    return saved != currentVersion;
  }

  Future<void> markWhatsNewSeen(String version) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastVersionKey, version);
  }
}
