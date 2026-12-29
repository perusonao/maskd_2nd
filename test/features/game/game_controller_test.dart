import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maskd_2nd/features/game/game_screen.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/game/models/game_state.dart';
import 'package:maskd_2nd/features/game/models/player_state.dart';
import 'package:maskd_2nd/features/game/state/game_controller.dart';

/// 常に撤退判定側に倒れる乱数（初級CPUは弱い札で撤退する）。
class _LowRandom implements Random {
  @override
  double nextDouble() => 0;

  @override
  int nextInt(int max) => 0;

  @override
  bool nextBool() => false;
}

const _playerCard = GameCard(attribute: CardAttribute.sun, number: 4);
const _cpuCard = GameCard(attribute: CardAttribute.moon, number: 0);

/// 相手が撤退し、プレイヤーに奇襲が残っていない局面から始める。
class _NoAmbushController extends GameController {
  _NoAmbushController(super.mode) : super(random: _LowRandom());

  @override
  GameState build() {
    super.build();
    return GameState(
      mode: mode,
      phase: GamePhase.selectingAction,
      player: const PlayerState(
        hand: [GameCard(attribute: CardAttribute.dark, number: 2)],
        selectedCard: _playerCard,
        ambushCardsRemaining: 0,
      ),
      cpu: const PlayerState(
        hand: [GameCard(attribute: CardAttribute.air, number: 1)],
        selectedCard: _cpuCard,
      ),
    );
  }
}

void main() {
  test('自動見逃し後もCPUが選び直して行動選択へ進む', () {
    final provider = gameControllerProvider(GameMode.cpuBeginner);
    final container = ProviderContainer(
      overrides: [
        gameControllerProvider.overrideWith2(_NoAmbushController.new),
      ],
    );
    addTearDown(container.dispose);
    container.listen(provider, (_, _) {});

    container.read(provider.notifier).chooseAction(PlayerAction.battle);

    final state = container.read(provider);
    expect(state.phase, GamePhase.selectingAction);
    expect(state.reselectingSide, isNull);
    expect(state.player.selectedCard, _playerCard);
    expect(state.cpu.selectedCard, isNotNull);
    expect(state.cpu.retreatCardsRemaining, 1);
    expect(state.cpuRepicked, isTrue);
  });

  testWidgets('自動見逃し後の画面は決戦ボタンを再表示する', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          gameControllerProvider.overrideWith2(_NoAmbushController.new),
        ],
        child: const MaterialApp(home: GameScreen(mode: GameMode.cpuBeginner)),
      ),
    );
    await tester.tap(find.byKey(const Key('battle-button')));
    await tester.pumpAndSettle();

    expect(find.text('相手の意思を読め'), findsOneWidget);
    expect(find.text('相手は撤退して選び直した。今度は来る？'), findsOneWidget);
    // 2行目の残り回数まで表示される。
    final subtitle = tester.widget<Text>(find.textContaining('残り ×'));
    expect(subtitle.maxLines, isNull);
    expect(subtitle.overflow, isNull);
    expect(find.byKey(const Key('battle-button')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
