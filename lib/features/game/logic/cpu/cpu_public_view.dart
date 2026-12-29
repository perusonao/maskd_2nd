import 'package:maskd_2nd/features/game/logic/battle_rules.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';

/// CPUが判断に利用できる情報だけを格納する。
///
/// プレイヤーの未公開属性を持つフィールドは意図的に存在しない。
/// 場のカードは、公開されている数字と推理できる属性候補だけを持つ。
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
    this.playerSelectedNumber,
    this.playerCandidates = const {},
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
  final int? playerSelectedNumber;
  final Set<CardAttribute> playerCandidates;

  /// [own]で決戦した場合の見込み。場のカードの数字が未公開ならnull。
  ///
  /// 属性は候補を等確率とみなす。pointsは得点差の期待値。
  ({double win, double lose, double points})? odds(GameCard own) {
    final number = playerSelectedNumber;
    if (number == null) return null;
    final attributes = playerCandidates.isEmpty
        ? CardAttribute.values
        : playerCandidates;
    var win = 0;
    var lose = 0;
    for (final attribute in attributes) {
      final outcome = BattleRules.resolve(
        playerCard: GameCard(attribute: attribute, number: number),
        cpuCard: own,
      ).outcome;
      if (outcome == BattleOutcome.cpuWin) win++;
      if (outcome == BattleOutcome.playerWin) lose++;
    }
    final winRate = win / attributes.length;
    final loseRate = lose / attributes.length;
    return (
      win: winRate,
      lose: loseRate,
      points: winRate * number - loseRate * own.number,
    );
  }

  double get playerRetreatRate {
    if (playerActionHistory.isEmpty) return 0;
    final retreats = playerActionHistory
        .where((action) => action == PlayerAction.retreat)
        .length;
    return retreats / playerActionHistory.length;
  }
}
