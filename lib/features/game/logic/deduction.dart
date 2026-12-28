import 'package:maskd_2nd/features/game/logic/deal_rules.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';

/// 看破: 公開情報から、相手の伏せカードの属性候補を絞り込む。
abstract final class Deduction {
  /// [number]の相手カードがとり得る属性を返す。
  ///
  /// 使うのは、自分に配られた全カード[ownDeal]（手札・場・使用済み）と、
  /// 相手の使用済みカード[opponentUsed]だけ。相手の未公開カードは受け取らない。
  /// 相手の残り全カードへの割り当てを総当たりし、矛盾しないものだけを数える。
  /// 配札ルールに合わない入力では空を返す。
  static Set<CardAttribute> candidates({
    required List<GameCard> ownDeal,
    required List<GameCard> opponentUsed,
    required int number,
  }) {
    final usedNumbers = {for (final card in opponentUsed) card.number};
    final unknown = [
      for (var n = 0; n < DealRules.handSize; n++)
        if (!usedNumbers.contains(n)) n,
    ];
    if (!unknown.contains(number)) return const {};
    // 対象の数字から割り当てて、見つかった属性ごとに打ち切る。
    unknown
      ..remove(number)
      ..insert(0, number);
    final taken = {for (final card in ownDeal) card.id};
    if (opponentUsed.any((card) => taken.contains(card.id))) return const {};

    final result = <CardAttribute>{};
    for (final extra in DealRules.extraAttributes) {
      final remaining = DealRules.composition(extra);
      if (!opponentUsed.every((card) => remaining.remove(card.attribute))) {
        continue;
      }
      if (remaining.length != unknown.length) continue;

      bool assign(int index) {
        if (index == unknown.length) return true;
        for (var i = 0; i < remaining.length; i++) {
          final attribute = remaining[i];
          if (taken.contains(
            GameCard(attribute: attribute, number: unknown[index]).id,
          )) {
            continue;
          }
          remaining.removeAt(i);
          final ok = assign(index + 1);
          remaining.insert(i, attribute);
          if (ok) return true;
        }
        return false;
      }

      for (var i = 0; i < remaining.length; i++) {
        final attribute = remaining[i];
        if (result.contains(attribute) ||
            taken.contains(GameCard(attribute: attribute, number: number).id)) {
          continue;
        }
        remaining.removeAt(i);
        if (assign(1)) result.add(attribute);
        remaining.insert(i, attribute);
      }
    }
    return result;
  }
}
