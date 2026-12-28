import 'package:maskd_2nd/features/game/models/battle_result.dart';

/// 結果内訳に表示する1ラウンド分の記録。
class RoundRecord {
  const RoundRecord({required this.round, this.battle});

  final int round;

  /// 両者撤退のラウンドはnull。
  final BattleResult? battle;
}
