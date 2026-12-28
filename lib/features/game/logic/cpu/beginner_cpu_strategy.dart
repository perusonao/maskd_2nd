import 'dart:math';

import 'package:maskd_2nd/features/game/logic/cpu/cpu_public_view.dart';
import 'package:maskd_2nd/features/game/logic/cpu/cpu_strategy.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';

/// 高い数字を温存し、弱い札では撤退しがちな読みやすいCPU。
///
/// 読みやすさを残しつつ、完全な決定論にならない程度に行動を揺らす。
class BeginnerCpuStrategy implements CpuStrategy {
  BeginnerCpuStrategy(this._random);

  final Random _random;

  /// 0/1でも決戦する確率。
  static const weakBattleChance = 0.2;

  /// 2で撤退する確率。
  static const middleRetreatChance = 0.2;

  /// 相手の数字を見て、不利・有利なときに撤退確率を動かす幅。
  static const oddsAdjustment = 0.2;

  @override
  GameCard chooseCard(CpuPublicView view) {
    final cards = [...view.cpuHand]..sort((a, b) => a.number - b.number);
    if (cards.length <= 2) return cards.last;

    // 5を最後まで残しやすくし、低～中数字を素直に順番に出す。
    final safePool = cards.where((card) => card.number < 5).toList();
    final index = _random.nextInt(min(3, safePool.length));
    return safePool[index];
  }

  @override
  PlayerAction chooseAction(CpuPublicView view) {
    if (view.cpuRetreats == 0) return PlayerAction.battle;
    final card = view.cpuSelectedCard;
    if (card == null) return PlayerAction.battle;
    var retreatChance = switch (card.number) {
      0 || 1 => 1 - weakBattleChance,
      2 => middleRetreatChance,
      _ => 0.0,
    };
    final odds = view.odds(card);
    if (odds != null) {
      if (odds.lose > odds.win) {
        // 弱い札でも2割は決戦する読みやすさを保つ。
        retreatChance = min(
          retreatChance + oddsAdjustment,
          1 - weakBattleChance,
        );
      } else if (odds.win > odds.lose) {
        retreatChance = max(retreatChance - oddsAdjustment, 0);
      }
    }
    return _random.nextDouble() < retreatChance
        ? PlayerAction.retreat
        : PlayerAction.battle;
  }

  @override
  bool shouldAmbush(CpuPublicView view) => false;
}
