import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:maskd_2nd/features/game/logic/cpu/beginner_cpu_strategy.dart';
import 'package:maskd_2nd/features/game/logic/cpu/cpu_public_view.dart';
import 'package:maskd_2nd/features/game/logic/initial_hand_factory.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';

void main() {
  test('生成される手札は0〜5を1枚ずつ持つ', () {
    for (var seed = 0; seed < 100; seed++) {
      final hand = InitialHandFactory.createHand(Random(seed));
      expect(hand.map((card) => card.number).toSet(), {0, 1, 2, 3, 4, 5});
      expect(hand, hasLength(6));
    }
  });

  test('CPUの判断入力にプレイヤーの非公開カードを含めない', () {
    final view = CpuPublicView(
      cpuHand: const [
        GameCard(attribute: CardAttribute.sun, number: 0),
        GameCard(attribute: CardAttribute.moon, number: 2),
        GameCard(attribute: CardAttribute.dark, number: 5),
      ],
      cpuSelectedCard: null,
      cpuUsedCards: const [],
      playerUsedCards: const [],
      cpuScore: 0,
      playerScore: 0,
      cpuRetreats: 2,
      cpuAmbushes: 1,
      playerRetreats: 2,
      playerAmbushes: 1,
      playerActionHistory: const [],
      round: 1,
    );

    final choice = BeginnerCpuStrategy(Random(1)).chooseCard(view);
    expect(choice.number, isNot(5));
    // CpuPublicViewのAPIにはplayerSelectedCard自体が存在しない。
    expect(view.playerUsedCards, isEmpty);
  });

  test('初級CPUは弱い札で撤退し、奇襲しない', () {
    final view = CpuPublicView(
      cpuHand: const [],
      cpuSelectedCard: const GameCard(attribute: CardAttribute.sun, number: 1),
      cpuUsedCards: const [],
      playerUsedCards: const [],
      cpuScore: 0,
      playerScore: 0,
      cpuRetreats: 2,
      cpuAmbushes: 1,
      playerRetreats: 2,
      playerAmbushes: 1,
      playerActionHistory: const [],
      round: 1,
    );
    final strategy = BeginnerCpuStrategy(Random(1));
    expect(strategy.chooseAction(view), PlayerAction.retreat);
    expect(strategy.shouldAmbush(view), isFalse);
  });
}
