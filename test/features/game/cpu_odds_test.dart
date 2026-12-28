import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:maskd_2nd/features/game/logic/cpu/beginner_cpu_strategy.dart';
import 'package:maskd_2nd/features/game/logic/cpu/cpu_public_view.dart';
import 'package:maskd_2nd/features/game/logic/cpu/cpu_strategy.dart';
import 'package:maskd_2nd/features/game/logic/cpu/intermediate_cpu_strategy.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';

CpuPublicView _view({
  required GameCard own,
  required int number,
  required Set<CardAttribute> candidates,
}) => CpuPublicView(
  cpuHand: const [],
  cpuSelectedCard: own,
  cpuUsedCards: const [],
  playerUsedCards: const [],
  cpuScore: 0,
  playerScore: 0,
  cpuRetreats: 2,
  cpuAmbushes: 1,
  playerRetreats: 2,
  playerAmbushes: 1,
  playerActionHistory: const [],
  round: 3,
  playerSelectedNumber: number,
  playerCandidates: candidates,
);

double _retreatRate(CpuStrategy strategy, CpuPublicView view) {
  var retreats = 0;
  for (var i = 0; i < 2000; i++) {
    if (strategy.chooseAction(view) == PlayerAction.retreat) retreats++;
  }
  return retreats / 2000;
}

void main() {
  const three = GameCard(attribute: CardAttribute.sun, number: 3);
  // SUN 3は MOON に勝ち、DARK に負ける。
  final good = _view(own: three, number: 5, candidates: {CardAttribute.moon});
  final bad = _view(own: three, number: 5, candidates: {CardAttribute.dark});

  test('初級は不利な相手には撤退し、有利なら決戦する', () {
    final strategy = BeginnerCpuStrategy(Random(1));
    expect(_retreatRate(strategy, bad), closeTo(.2, .03));
    expect(_retreatRate(strategy, good), 0);
  });

  test('初級は弱い札で不利でも約2割は決戦する', () {
    final view = _view(
      own: const GameCard(attribute: CardAttribute.sun, number: 1),
      number: 5,
      candidates: {CardAttribute.dark},
    );
    expect(
      _retreatRate(BeginnerCpuStrategy(Random(2)), view),
      closeTo(.8, .03),
    );
  });

  test('中級は見込みが悪いほど撤退し、有利な時だけ奇襲する', () {
    final strategy = IntermediateCpuStrategy(Random(3));
    expect(
      _retreatRate(strategy, bad),
      greaterThan(_retreatRate(strategy, good) + .4),
    );
    var ambushes = 0;
    for (var i = 0; i < 100; i++) {
      expect(strategy.shouldAmbush(bad), isFalse);
      if (strategy.shouldAmbush(good)) ambushes++;
    }
    expect(ambushes, greaterThan(50));
  });
}
