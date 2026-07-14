import 'package:bird_flame/app/app_scope.dart';
import 'package:bird_flame/game/player_data.dart';
import 'package:bird_flame/screens/main_screen.dart';
import 'package:flutter/material.dart';

class BirdFlameApp extends StatelessWidget {
  const BirdFlameApp({super.key, required this.playerData});

  final PlayerData playerData;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      playerData: playerData,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Bird Flame',
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Game',
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.lightBlue,
            brightness: Brightness.dark,
          ),
        ),
        home: const MainMenuScreen(),
      ),
    );
  }
}
