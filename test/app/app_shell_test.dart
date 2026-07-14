import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bird_flame/app/app_nav.dart';
import 'package:bird_flame/app/app_scope.dart';
import 'package:bird_flame/game/player_data.dart';

void main() {
  testWidgets('AppScope exposes playerData', (tester) async {
    final playerData = PlayerData();
    await tester.pumpWidget(
      AppScope(
        playerData: playerData,
        child: MaterialApp(
          home: Builder(
            builder: (context) {
              final scoped = AppScope.player(context);
              return Text(scoped == playerData ? 'ok' : 'fail');
            },
          ),
        ),
      ),
    );
    expect(find.text('ok'), findsOneWidget);
  });

  testWidgets('AppNav push and close', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () {
                AppNav.push(
                  context,
                  Scaffold(
                    body: TextButton(
                      onPressed: () => AppNav.close(context),
                      child: const Text('close'),
                    ),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('close'), findsOneWidget);

    await tester.tap(find.text('close'));
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });
}
