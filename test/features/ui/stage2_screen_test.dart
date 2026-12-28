import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maskd_2nd/app/theme/app_theme.dart';
import 'package:maskd_2nd/features/game/game_screen.dart';
import 'package:maskd_2nd/features/game/logic/game_engine.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/game/models/game_state.dart';
import 'package:maskd_2nd/features/game/models/player_state.dart';
import 'package:maskd_2nd/features/game/state/game_controller.dart';
import 'package:maskd_2nd/features/game/widgets/attribute_help.dart';
import 'package:maskd_2nd/features/tutorial/tutorial_screen.dart';

const _hand = [
  GameCard(attribute: CardAttribute.sun, number: 0),
  GameCard(attribute: CardAttribute.moon, number: 1),
  GameCard(attribute: CardAttribute.dark, number: 2),
  GameCard(attribute: CardAttribute.air, number: 3),
  GameCard(attribute: CardAttribute.kaos, number: 4),
  GameCard(attribute: CardAttribute.sun, number: 5),
];

const _cpuHand = [
  GameCard(attribute: CardAttribute.moon, number: 0),
  GameCard(attribute: CardAttribute.dark, number: 1),
  GameCard(attribute: CardAttribute.sun, number: 2),
  GameCard(attribute: CardAttribute.kaos, number: 3),
  GameCard(attribute: CardAttribute.air, number: 4),
  GameCard(attribute: CardAttribute.moon, number: 5),
];

class _Fixed extends GameController {
  _Fixed(super.mode, this.fixed) : super(random: Random(1));

  final GameState fixed;

  @override
  GameState build() {
    super.build();
    return fixed;
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget home, {
  GameState? state,
  double scale = 1,
}) async {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (state != null)
          gameControllerProvider.overrideWith2((mode) => _Fixed(mode, state)),
      ],
      child: MaterialApp(theme: AppTheme.light, home: home),
    ),
  );
  await tester.pumpAndSettle();
}

GameState _facing({List<GameCard> cpuUsed = const []}) => GameState(
  mode: GameMode.cpuBeginner,
  phase: GamePhase.selectingAction,
  player: const PlayerState(
    hand: [],
    selectedCard: GameCard(attribute: CardAttribute.kaos, number: 4),
    usedCards: [
      GameCard(attribute: CardAttribute.sun, number: 0),
      GameCard(attribute: CardAttribute.moon, number: 1),
      GameCard(attribute: CardAttribute.dark, number: 2),
      GameCard(attribute: CardAttribute.air, number: 3),
      GameCard(attribute: CardAttribute.sun, number: 5),
    ],
  ),
  cpu: PlayerState(
    hand: const [],
    selectedCard: const GameCard(attribute: CardAttribute.dark, number: 4),
    usedCards: cpuUsed,
  ),
);

/// 両者撤退2回と決戦6回で、内訳が最大の8行になる試合。
GameState _finished() {
  var state = const GameState(
    mode: GameMode.cpuBeginner,
    phase: GamePhase.selectingCard,
    player: PlayerState(hand: _hand),
    cpu: PlayerState(hand: _cpuHand),
  );
  for (final action in [
    PlayerAction.retreat,
    PlayerAction.retreat,
    ...List.filled(6, PlayerAction.battle),
  ]) {
    state = GameEngine.placeCards(
      GameEngine.nextRound(state),
      playerCard: state.player.hand.first,
      cpuCard: state.cpu.hand.first,
    );
    state = GameEngine.chooseActions(
      state,
      playerAction: action,
      cpuAction: action,
    );
  }
  return state;
}

void main() {
  const screen = GameScreen(mode: GameMode.cpuBeginner);

  for (final scale in [1.0, 1.25]) {
    testWidgets('相手は数字だけ、自分は表向きで表示する（倍率$scale）', (tester) async {
      await _pump(tester, screen, state: _facing(), scale: scale);

      expect(find.byKey(const Key('hidden-card-number')), findsOneWidget);
      // 相手の属性名は出ず、自分のKAOSは見える。
      expect(find.text('KAOS'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('属性が隠れたカード 数字 4')), findsOneWidget);
      expect(find.text('候補'), findsOneWidget);
      expect(find.text('最終ラウンド  得点2倍'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('候補が1つなら看破を表示する（倍率$scale）', (tester) async {
      await _pump(
        tester,
        screen,
        scale: scale,
        state: _facing(
          cpuUsed: const [
            GameCard(attribute: CardAttribute.moon, number: 0),
            GameCard(attribute: CardAttribute.sun, number: 1),
            GameCard(attribute: CardAttribute.kaos, number: 2),
            GameCard(attribute: CardAttribute.moon, number: 3),
            GameCard(attribute: CardAttribute.air, number: 5),
          ],
        ),
      );

      expect(find.text('看破！'), findsOneWidget);
      expect(find.byKey(const Key('candidate-dark')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('8ラウンドの結果内訳を1画面に表示する（倍率$scale）', (tester) async {
      await _pump(tester, screen, state: _finished(), scale: scale);

      expect(find.byKey(const Key('result-total')), findsOneWidget);
      for (var round = 1; round <= 8; round++) {
        expect(find.byKey(Key('result-round-$round')), findsOneWidget);
      }
      expect(find.textContaining('(2倍)'), findsOneWidget);
      expect(find.text('ホームへ'), findsOneWidget);
      expect(find.byType(Scrollable), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('属性ヘルプは320x568に収まる（倍率$scale）', (tester) async {
      await _pump(
        tester,
        const Scaffold(body: AttributeHelpDialog(tutorial: true)),
        scale: scale,
      );
      expect(find.textContaining('同じ属性・数字の札は1枚'), findsOneWidget);
      expect(
        tester.getRect(find.byKey(const Key('attribute-guide-ack'))).bottom,
        lessThanOrEqualTo(568),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('チュートリアルはイントロからも訓練中からもCPU戦へスキップできる（倍率$scale）', (tester) async {
      for (final introSteps in [0, 4]) {
        await _pump(
          tester,
          TutorialScreen(key: ValueKey(introSteps)),
          scale: scale,
        );
        for (var i = 0; i < introSteps; i++) {
          await tester.tap(find.byKey(const Key('intro-next')));
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const Key('tutorial-skip')));
        await tester.pumpAndSettle();
        expect(find.byType(GameScreen), findsOneWidget);
        expect(find.text('CPU 初級'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      }
    });
  }

  for (final scale in [1.0, 1.25]) {
    testWidgets('チュートリアル全体が320x568ではみ出さない（倍率$scale）', (tester) async {
      await _pump(tester, const TutorialScreen(), scale: scale);
      bool shown(Finder finder) => finder.evaluate().isNotEmpty;

      for (var step = 0; step < 120; step++) {
        expect(tester.takeException(), isNull, reason: 'step $step');
        if (shown(find.text('ホームへ'))) break;
        final buttons = [
          'intro-next',
          'lesson-begin',
          'attribute-guide-ack',
          'evidence-next',
          'quiz-protect',
          'quiz-use-read',
          'ambush-story-next',
          'tutorial-retreat',
          'tutorial-ambush',
          'tutorial-read-battle',
          'lesson-next',
        ].map((key) => find.byKey(Key(key))).where(shown);
        if (buttons.isNotEmpty) {
          await tester.tap(buttons.first);
        } else {
          // 正解のカード（レッスンごとに1枚）を選ぶ。
          final card = ['sun-5', 'sun-4', 'sun-1', 'moon-1', 'moon-4', 'dark-2']
              .map((id) => find.byKey(Key('tutorial-card-$id')))
              .where(shown)
              .first;
          await tester.tap(card);
        }
        await tester.pumpAndSettle();
      }
      expect(find.text('ホームへ'), findsOneWidget);
    });
  }
}
