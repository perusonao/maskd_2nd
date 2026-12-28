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

  CpuPublicView viewWith({
    int? selected,
    List<int> hand = const [],
    int retreats = 2,
  }) => CpuPublicView(
    cpuHand: [
      for (final number in hand)
        GameCard(attribute: CardAttribute.sun, number: number),
    ],
    cpuSelectedCard: selected == null
        ? null
        : GameCard(attribute: CardAttribute.sun, number: selected),
    cpuUsedCards: const [],
    playerUsedCards: const [],
    cpuScore: 0,
    playerScore: 0,
    cpuRetreats: retreats,
    cpuAmbushes: 1,
    playerRetreats: 2,
    playerAmbushes: 1,
    playerActionHistory: const [],
    round: 1,
  );

  double retreatRate(int number) {
    final strategy = BeginnerCpuStrategy(Random(7));
    var retreats = 0;
    for (var i = 0; i < 2000; i++) {
      if (strategy.chooseAction(viewWith(selected: number)) ==
          PlayerAction.retreat) {
        retreats++;
      }
    }
    return retreats / 2000;
  }

  test('初級CPUは0/1で約8割撤退、2は時々撤退、3以上は決戦する', () {
    expect(retreatRate(0), closeTo(.8, .03));
    expect(retreatRate(1), closeTo(.8, .03));
    expect(retreatRate(2), closeTo(.2, .03));
    for (final number in [3, 4, 5]) {
      expect(retreatRate(number), 0);
    }
  });

  test('初級CPUは撤退が尽きると決戦し、奇襲しない', () {
    final strategy = BeginnerCpuStrategy(Random(1));
    final view = viewWith(selected: 0, retreats: 0);
    expect(strategy.chooseAction(view), PlayerAction.battle);
    expect(strategy.shouldAmbush(view), isFalse);
  });

  test('初級CPUは低い方から3枚の中で選び、5は温存する', () {
    final strategy = BeginnerCpuStrategy(Random(3));
    final picked = {
      for (var i = 0; i < 200; i++)
        strategy.chooseCard(viewWith(hand: [0, 1, 2, 3, 4, 5])).number,
    };
    expect(picked, {0, 1, 2});
  });
}
