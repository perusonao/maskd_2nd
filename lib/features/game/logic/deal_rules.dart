import 'package:maskd_2nd/features/game/models/game_card.dart';

/// 配札の公開ルール。看破はこの情報を前提に候補を絞り込む。
///
/// - 手札は全5属性を1枚ずつ + 基本属性(SUN/MOON/DARK)のどれかをもう1枚
/// - 両者の間で、同じ属性・数字のカードは存在しない
abstract final class DealRules {
  static const handSize = 6;

  static const extraAttributes = [
    CardAttribute.sun,
    CardAttribute.moon,
    CardAttribute.dark,
  ];

  static List<CardAttribute> composition(CardAttribute extra) => [
    ...CardAttribute.values,
    extra,
  ];
}
