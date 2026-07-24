import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';

class BattleResult {
  const BattleResult({
    required this.outcome,
    required this.playerCard,
    required this.cpuCard,
    required this.pointsAwarded,
    required this.reason,
  });

  final BattleOutcome outcome;
  final GameCard playerCard;
  final GameCard cpuCard;
  final int pointsAwarded;
  final String reason;
}
