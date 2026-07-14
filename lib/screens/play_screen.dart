import 'package:bird_flame/app/app_nav.dart';
import 'package:bird_flame/game/fluty_bird_game.dart';
import 'package:bird_flame/game/player_data.dart';
import 'package:bird_flame/screens/game_over_screen.dart';
import 'package:bird_flame/screens/scores_screen.dart';
import 'package:bird_flame/services/onboarding_service.dart';
import 'package:bird_flame/widgets/onboarding_overlay.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

/// Dedicated play route — Flame [GameWidget] lives only here.
class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key, required this.playerData});

  final PlayerData playerData;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> with WidgetsBindingObserver {
  late final FlutyBirdGame _game;
  bool _showOnboarding = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _game = FlutyBirdGame();
    _showOnboarding = OnboardingService.shouldShowPlayTip;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      if (!_game.paused && !_game.isHit) {
        _game.pauseEngine();
      }
    } else if (state == AppLifecycleState.resumed) {
      if (_game.paused &&
          !_game.isHit &&
          !_game.waitingForStart &&
          !_showOnboarding) {
        _game.resumeEngine();
      }
    }
  }

  void _finishOnboarding() {
    setState(() => _showOnboarding = false);
    _game.startRun();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Semantics(
        label: 'Partie Bird Flame',
        child: Stack(
          fit: StackFit.expand,
          children: [
            GameWidget(
              game: _game,
              overlayBuilderMap: {
                GameOverScreen.id: (overlayContext, game) {
                  return GameOverScreen(
                    game: game as FlutyBirdGame,
                    onExitToMenu: () {
                      if (mounted) Navigator.of(context).pop();
                    },
                    onOpenScores: () {
                      AppNav.push(context, const ScoresScreen());
                    },
                  );
                },
              },
            ),
            if (_showOnboarding)
              PlayOnboardingOverlay(onDismiss: _finishOnboarding),
          ],
        ),
      ),
    );
  }
}
