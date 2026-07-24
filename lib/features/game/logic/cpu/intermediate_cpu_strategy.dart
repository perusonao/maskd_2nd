import 'dart:math';

import 'package:maskd_2nd/features/game/logic/cpu/cpu_public_view.dart';
import 'package:maskd_2nd/features/game/logic/cpu/cpu_strategy.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';

/// 公開履歴からプレイヤーの撤退傾向を読み、時々パターンを崩すCPU。
class IntermediateCpuStrategy implements CpuStrategy {
  IntermediateCpuStrategy(this._random);

  final Random _random;
  int? _lastNumber;

  @override
  GameCard chooseCard(CpuPublicView view) {
    final cards = [...view.cpuHand];
    final highFirst = view.round <= 2 && _random.nextDouble() < 0.4;
    cards.sort(
      (a, b) => highFirst
          ? b.number.compareTo(a.number)
          : _cardValue(b, view).compareTo(_cardValue(a, view)),
    );
    var selected = cards.first;
    if (_lastNumber == selected.number && cards.length > 1) {
      selected = cards[1];
    }
    _lastNumber = selected.number;
    return selected;
  }

  @override
  PlayerAction chooseAction(CpuPublicView view) {
    if (view.cpuRetreats == 0) return PlayerAction.battle;
    final card = view.cpuSelectedCard;
    if (card == null) return PlayerAction.battle;

    final bluffRetreat = card.number >= 4 && _random.nextDouble() < 0.18;
    if (bluffRetreat) return PlayerAction.retreat;

    final pressure = view.playerRetreatRate >= 0.45;
    final battleChance = switch (card.number) {
      0 => pressure ? 0.58 : 0.32,
      1 => pressure ? 0.65 : 0.42,
      2 => 0.62,
      _ => 0.86,
    };
    return _random.nextDouble() < battleChance
        ? PlayerAction.battle
        : PlayerAction.retreat;
  }

  @override
  bool shouldAmbush(CpuPublicView view) {
    if (view.cpuAmbushes == 0) return false;
    final card = view.cpuSelectedCard;
    if (card == null) return false;
    final importantMoment =
        view.cpuHand.length <= 2 || view.cpuScore < view.playerScore;
    final opponentOftenRetreats = view.playerRetreatRate >= 0.4;
    return card.number >= 3 &&
        (importantMoment || opponentOftenRetreats) &&
        _random.nextDouble() < 0.75;
  }

  int _cardValue(GameCard card, CpuPublicView view) {
    var value = card.number * 10;
    if (card.attribute == CardAttribute.kaos) value += 5;
    if (card.attribute == CardAttribute.air) value -= 3;
    final playerUsedFive = view.playerUsedCards.any((card) => card.number == 5);
    if (playerUsedFive && card.number >= 3) value += 3;
    if (view.cpuUsedCards.any((used) => used.number == card.number - 1)) {
      value -= 2;
    }
    return value + _random.nextInt(7);
  }
}
