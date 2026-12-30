import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppStage { splash, onboarding, home }

const String _kOnboardingCompletedKey = 'weeklybyte_onboarding_completed';

/// Controls whether the user sees the animated splash screen, onboarding flow,
/// or main WeeklyByte navigation shell.
class AppStageNotifier extends Notifier<AppStage> {
  @override
  AppStage build() => AppStage.splash;

  Future<void> finishSplash() async {
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getBool(_kOnboardingCompletedKey) ?? false;
    state = completed ? AppStage.home : AppStage.onboarding;
  }

  Future<void> completeOnboarding() async {
    state = AppStage.home;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingCompletedKey, true);
  }

  void skipOnboarding() {
    state = AppStage.home;
    SharedPreferences.getInstance().then(
      (prefs) => prefs.setBool(_kOnboardingCompletedKey, true),
    );
  }

  void replayOnboarding() {
    state = AppStage.onboarding;
  }
}

final appStageProvider = NotifierProvider<AppStageNotifier, AppStage>(
  AppStageNotifier.new,
);
