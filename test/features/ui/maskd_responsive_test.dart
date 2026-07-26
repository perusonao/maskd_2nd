import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maskd_2nd/app/theme/app_theme.dart';
import 'package:maskd_2nd/features/game/game_screen.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/home/home_screen.dart';
import 'package:maskd_2nd/features/tutorial/tutorial_screen.dart';

void main() {
  Future<void> pumpPhone(
    WidgetTester tester,
    Widget screen, {
    Size size = const Size(360, 640),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: AppTheme.light, home: screen),
      ),
    );
    await tester.pump();
  }

  testWidgets('ホームは360x640で4つの挑戦をスクロールなしで表示する', (tester) async {
    await pumpPhone(tester, const HomeScreen());

    expect(find.byKey(const Key('tutorial-mode')), findsOneWidget);
    expect(find.byKey(const Key('beginner-mode')), findsOneWidget);
    expect(find.byKey(const Key('intermediate-mode')), findsOneWidget);
    expect(find.byKey(const Key('online-mode')), findsOneWidget);
    expect(find.text('ルールを体験する'), findsOneWidget);
    expect(find.textContaining('推理入門'), findsOneWidget);
    expect(find.textContaining('心理戦'), findsWidgets);
    expect(find.textContaining('人間を読む'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('チュートリアルINTROは360x640で4ページを表示できる', (tester) async {
    await pumpPhone(tester, const TutorialScreen());

    for (var page = 1; page <= 4; page++) {
      expect(find.text('INTRO  $page/4'), findsOneWidget);
      expect(tester.takeException(), isNull);
      if (page < 4) {
        await tester.tap(find.byKey(const Key('intro-next')));
        await tester.pump();
      }
    }
    expect(find.byType(GameScreen), findsNothing);
  });

  testWidgets('対戦画面は小型の320x568でも進行操作を表示する', (tester) async {
    await pumpPhone(
      tester,
      const GameScreen(mode: GameMode.cpuBeginner),
      size: const Size(320, 568),
    );

    await tester.tap(find.byKey(const Key('hand-card-0')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('battle-button')), findsOneWidget);
    expect(find.byKey(const Key('retreat-button')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
