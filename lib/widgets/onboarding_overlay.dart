import 'package:bird_flame/services/onboarding_service.dart';
import 'package:flutter/material.dart';

/// Compact first-run tip shown over the play screen (~10s or until tap).
class PlayOnboardingOverlay extends StatefulWidget {
  const PlayOnboardingOverlay({
    super.key,
    required this.onDismiss,
  });

  final VoidCallback onDismiss;

  @override
  State<PlayOnboardingOverlay> createState() => _PlayOnboardingOverlayState();
}

class _PlayOnboardingOverlayState extends State<PlayOnboardingOverlay> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(seconds: 10), () {
      if (mounted) _dismiss();
    });
  }

  Future<void> _dismiss() async {
    await OnboardingService.markPlayTipSeen();
    if (mounted) widget.onDismiss();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Tutoriel. Touchez l\'écran pour faire voler l\'oiseau. '
          'Attention aux rafales de vent. Passez au centre pour un Perfect.',
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _dismiss,
        child: Container(
          color: Colors.black54,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Material(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Comment jouer',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Game',
                      ),
                    ),
                    const SizedBox(height: 16),
                    _tip(Icons.touch_app, 'Touche pour voler'),
                    _tip(Icons.air, 'Les rafales de vent poussent l\'oiseau'),
                    _tip(Icons.star, 'Passe au centre = Perfect + combo'),
                    const SizedBox(height: 16),
                    Text(
                      'Touche pour commencer',
                      style: TextStyle(
                        color: Colors.lightBlueAccent.shade100,
                        fontSize: 14,
                        fontFamily: 'Game',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tip(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: Colors.amber, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontFamily: 'Game',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One-time welcome dialog on the main menu.
class WelcomeDialog extends StatelessWidget {
  const WelcomeDialog({super.key});

  static Future<void> showIfNeeded(BuildContext context) async {
    if (!OnboardingService.shouldShowWelcome) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const WelcomeDialog(),
    );
    await OnboardingService.markWelcomeSeen();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.grey[900],
      title: const Text(
        'Bienvenue dans Bird Flame',
        style: TextStyle(color: Colors.white, fontFamily: 'Game'),
      ),
      content: const Text(
        'Évite les piliers, vise les Perfect, et méfie-toi du vent.\n\n'
        'Bonne chance !',
        style: TextStyle(color: Colors.white70, fontFamily: 'Game'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('JOUER', style: TextStyle(fontFamily: 'Game')),
        ),
      ],
    );
  }
}
