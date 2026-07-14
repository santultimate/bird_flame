import 'package:bird_flame/game/player_data.dart';
import 'package:flutter/material.dart';

/// Shared app services available under [BirdFlameApp].
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.playerData,
    required super.child,
  });

  final PlayerData playerData;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in tree');
    return scope!;
  }

  static PlayerData player(BuildContext context) => of(context).playerData;

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      playerData != oldWidget.playerData;
}
