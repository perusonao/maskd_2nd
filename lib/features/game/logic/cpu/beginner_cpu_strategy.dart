import 'dart:math';

import 'package:maskd_2nd/features/game/logic/cpu/cpu_public_view.dart';
import 'package:maskd_2nd/features/game/logic/cpu/cpu_strategy.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';

/// 高い数字を温存し、明確に弱い札でだけ撤退する読みやすいCPU。
class BeginnerCpuStrategy implements CpuStrategy {
  BeginnerCpuStrategy(this._random);

  final Random _random;

  @override
  GameCard chooseCard(CpuPublicView view) {
    final cards = [...view.cpuHand]..sort((a, b) => a.number - b.number);
    if (cards.length <= 2) return cards.last;

    // 5を最後まで残しやすくし、低～中数字を素直に順番に出す。
    final safePool = cards.where((card) => card.number < 5).toList();
    final index = _random.nextInt(min(2, safePool.length));
    return safePool[index];
  }

  @override
  PlayerAction chooseAction(CpuPublicView view) {
    if (view.cpuRetreats == 0) return PlayerAction.battle;
    final card = view.cpuSelectedCard;
    if (card == null) return PlayerAction.battle;
    return card.number <= 1 ? PlayerAction.retreat : PlayerAction.battle;
  }

  @override
  bool shouldAmbush(CpuPublicView view) => false;
}
