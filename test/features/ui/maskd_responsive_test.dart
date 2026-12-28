import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maskd_2nd/app/theme/app_theme.dart';
import 'package:maskd_2nd/features/game/game_screen.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/game/state/game_controller.dart';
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

  testWidgets('320x568で手札は見切れず44px以上のタップ領域を持つ', (tester) async {
    await pumpPhone(
      tester,
      const GameScreen(mode: GameMode.cpuBeginner),
      size: const Size(320, 568),
    );

    final screen = tester.getRect(find.byType(GameScreen));
    for (var number = 0; number <= 5; number++) {
      final card = tester.getRect(find.byKey(Key('hand-card-$number')));
      final cell = tester.getRect(find.byKey(Key('hand-cell-$number')));
      expect(card.height, 50);
      expect(cell.height, greaterThanOrEqualTo(card.height));
      expect(card.top, greaterThanOrEqualTo(cell.top));
      expect(card.bottom, lessThanOrEqualTo(cell.bottom));
      expect(card.bottom, lessThanOrEqualTo(screen.bottom));
      expect(cell.width, greaterThanOrEqualTo(44));
      expect(cell.height, greaterThanOrEqualTo(44));
    }
    expect(find.byType(Scrollable), findsNothing);

    // カードの外側（余白）をタップしても選択できる。
    final cell = tester.getRect(find.byKey(const Key('hand-cell-0')));
    await tester.tapAt(cell.centerLeft + const Offset(2, 0));
    await tester.pump();
    expect(find.text('相手の意思を読め'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final scale in [1.0, 1.25]) {
    testWidgets('320x568・文字倍率$scaleで撤退・奇襲を含む対戦がはみ出さない', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final phases = <String>{};
      for (var seed = 0; seed < 12; seed++) {
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey(seed),
            overrides: [
              gameControllerProvider.overrideWith2(
                (mode) => GameController(mode, random: Random(seed)),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const GameScreen(mode: GameMode.cpuBeginner),
            ),
          ),
        );
        await tester.pumpAndSettle();

        bool shown(Finder finder) => finder.evaluate().isNotEmpty;
        for (var step = 0; step < 60; step++) {
          expect(tester.takeException(), isNull, reason: 'seed $seed/$step');
          phases.addAll(
            tester
                .widgetList<Text>(find.byKey(const Key('phase-title')))
                .map((text) => text.data!),
          );
          if (shown(find.text('ホームへ'))) break;
          final next = find.byKey(const Key('next-round-button'));
          final ambush = find.byKey(const Key('ambush-button'));
          final retreat = find.byKey(const Key('retreat-button'));
          final battle = find.byKey(const Key('battle-button'));
          if (shown(next)) {
            await tester.tap(next);
          } else if (shown(ambush)) {
            await tester.tap(seed.isEven ? ambush : find.text('見逃す'));
          } else if (shown(battle)) {
            // 撤退が尽きた後の撤退ボタンは無効なので、決戦にする。
            final canRetreat = !shown(find.textContaining('残り ×0'));
            await tester.tap(
              canRetreat && (seed + step).isEven ? retreat : battle,
            );
          } else {
            for (var number = 0; number <= 5; number++) {
              final card = find.byKey(Key('hand-card-$number'));
              if (shown(card)) {
                await tester.tap(card);
                await tester.pump();
                if (shown(battle)) break;
              }
            }
          }
          await tester.pump(const Duration(milliseconds: 1500));
          await tester.pumpAndSettle();
        }
        expect(find.text('ホームへ'), findsOneWidget, reason: 'seed $seed');
      }
      expect(phases, containsAll(['相手が撤退した', '結果を確認', '双方が撤退']));
    });
  }

  testWidgets('相性導線は文字付きで、320x568でヘルプを開ける', (tester) async {
    await pumpPhone(
      tester,
      const GameScreen(mode: GameMode.cpuBeginner),
      size: const Size(320, 568),
    );

    final button = find.byKey(const Key('attribute-help-button'));
    expect(
      find.descendant(of: button, matching: find.text('相性')),
      findsOneWidget,
    );
    expect(tester.getSize(button).width, greaterThanOrEqualTo(44));
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('属性ヘルプ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
