import 'package:shared_preferences/shared_preferences.dart';

/// First-run / tutorial flags.
class OnboardingService {
  static const _seenPlayTipKey = 'onboarding_play_tip_seen';
  static const _seenWelcomeKey = 'onboarding_welcome_seen';
  static const _reduceMotionKey = 'a11y_reduce_motion';

  static bool playTipSeen = false;
  static bool welcomeSeen = false;
  static bool reduceMotion = false;

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    playTipSeen = prefs.getBool(_seenPlayTipKey) ?? false;
    welcomeSeen = prefs.getBool(_seenWelcomeKey) ?? false;
    reduceMotion = prefs.getBool(_reduceMotionKey) ?? false;
  }

  static Future<void> markPlayTipSeen() async {
    playTipSeen = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_seenPlayTipKey, true);
  }

  static Future<void> markWelcomeSeen() async {
    welcomeSeen = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_seenWelcomeKey, true);
  }

  static Future<void> setReduceMotion(bool value) async {
    reduceMotion = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_reduceMotionKey, value);
  }

  static bool get shouldShowPlayTip => !playTipSeen;
  static bool get shouldShowWelcome => !welcomeSeen;
}
