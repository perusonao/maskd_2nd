import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';

class BattleResult {
  const BattleResult({
    required this.outcome,
    required this.playerCard,
    required this.cpuCard,
    required this.pointsAwarded,
    required this.reason,
    this.doubled = false,
  });

  final BattleOutcome outcome;
  final GameCard playerCard;
  final GameCard cpuCard;
  final int pointsAwarded;
  final String reason;

  /// 最終ラウンドの得点2倍が適用されたか。
  final bool doubled;
}
