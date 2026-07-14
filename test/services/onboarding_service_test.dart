import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bird_flame/services/onboarding_service.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await OnboardingService.initialize();
  });

  test('shows tips on fresh install', () {
    expect(OnboardingService.shouldShowPlayTip, true);
    expect(OnboardingService.shouldShowWelcome, true);
  });

  test('marks play tip seen', () async {
    await OnboardingService.markPlayTipSeen();
    expect(OnboardingService.shouldShowPlayTip, false);
  });

  test('persists reduce motion', () async {
    await OnboardingService.setReduceMotion(true);
    expect(OnboardingService.reduceMotion, true);

    SharedPreferences.setMockInitialValues({
      'a11y_reduce_motion': true,
      'onboarding_play_tip_seen': true,
      'onboarding_welcome_seen': true,
    });
    await OnboardingService.initialize();
    expect(OnboardingService.reduceMotion, true);
    expect(OnboardingService.shouldShowPlayTip, false);
  });
}
