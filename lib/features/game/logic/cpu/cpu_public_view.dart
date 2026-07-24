import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';

/// CPUが判断に利用できる情報だけを格納する。
///
/// プレイヤーの選択中カードや未公開属性を持つフィールドは意図的に存在しない。
class CpuPublicView {
  const CpuPublicView({
    required this.cpuHand,
    required this.cpuSelectedCard,
    required this.cpuUsedCards,
    required this.playerUsedCards,
    required this.cpuScore,
    required this.playerScore,
    required this.cpuRetreats,
    required this.cpuAmbushes,
    required this.playerRetreats,
    required this.playerAmbushes,
    required this.playerActionHistory,
    required this.round,
  });

  final List<GameCard> cpuHand;
  final GameCard? cpuSelectedCard;
  final List<GameCard> cpuUsedCards;
  final List<GameCard> playerUsedCards;
  final int cpuScore;
  final int playerScore;
  final int cpuRetreats;
  final int cpuAmbushes;
  final int playerRetreats;
  final int playerAmbushes;
  final List<PlayerAction> playerActionHistory;
  final int round;

  double get playerRetreatRate {
    if (playerActionHistory.isEmpty) return 0;
    final retreats = playerActionHistory
        .where((action) => action == PlayerAction.retreat)
        .length;
    return retreats / playerActionHistory.length;
  }
}
