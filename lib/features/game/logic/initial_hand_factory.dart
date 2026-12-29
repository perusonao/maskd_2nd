import 'dart:math';

import 'package:maskd_2nd/features/game/logic/deal_rules.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';

typedef Deal = ({List<GameCard> player, List<GameCard> cpu});

abstract final class InitialHandFactory {
  /// 両者の手札を配る。同じ属性・数字のカードは2枚存在しない。
  ///
  /// 引き直しはせず、条件を満たす並びから1つ選ぶ（必ず終了する）。
  static Deal createDeal(Random random) {
    final player = createHand(random);
    final legal = <List<CardAttribute>>[];
    void arrange(List<CardAttribute> rest, List<CardAttribute> picked) {
      if (rest.isEmpty) {
        legal.add(picked);
        return;
      }
      for (var i = 0; i < rest.length; i++) {
        if (rest[i] == player[picked.length].attribute) continue;
        arrange([...rest]..removeAt(i), [...picked, rest[i]]);
      }
    }

    for (final extra in DealRules.extraAttributes) {
      arrange(DealRules.composition(extra), const []);
    }
    return (player: player, cpu: _toHand(legal[random.nextInt(legal.length)]));
  }

  /// [DealRules]の構成で、数字0〜5を1枚ずつ持つ手札を作る。
  static List<GameCard> createHand(Random random) {
    final extra = DealRules
        .extraAttributes[random.nextInt(DealRules.extraAttributes.length)];
    final attributes = DealRules.composition(extra)..shuffle(random);
    return _toHand(attributes);
  }

  static List<GameCard> _toHand(List<CardAttribute> attributes) =>
      List.generate(
        attributes.length,
        (number) => GameCard(attribute: attributes[number], number: number),
        growable: false,
      );
}
