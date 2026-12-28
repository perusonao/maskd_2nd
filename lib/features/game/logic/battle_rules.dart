import 'package:maskd_2nd/features/game/models/battle_result.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';

abstract final class BattleRules {
  static const _beats = {
    CardAttribute.moon: CardAttribute.dark,
    CardAttribute.dark: CardAttribute.sun,
    CardAttribute.sun: CardAttribute.moon,
  };

  static BattleResult resolve({
    required GameCard playerCard,
    required GameCard cpuCard,
    bool finalRound = false,
  }) {
    final outcome = _judge(playerCard, cpuCard);
    final points = switch (outcome) {
      BattleOutcome.playerWin => cpuCard.number,
      BattleOutcome.cpuWin => playerCard.number,
      BattleOutcome.draw => 0,
    };
    final doubled = finalRound && outcome != BattleOutcome.draw;
    final reason = _reason(playerCard, cpuCard, outcome);
    return BattleResult(
      outcome: outcome,
      playerCard: playerCard,
      cpuCard: cpuCard,
      pointsAwarded: doubled ? points * 2 : points,
      reason: doubled ? '$reason（最終ラウンド2倍）' : reason,
      doubled: doubled,
    );
  }

  static BattleOutcome _judge(GameCard player, GameCard cpu) {
    if (player.attribute == CardAttribute.kaos &&
        cpu.attribute == CardAttribute.air) {
      return BattleOutcome.playerWin;
    }
    if (cpu.attribute == CardAttribute.kaos &&
        player.attribute == CardAttribute.air) {
      return BattleOutcome.cpuWin;
    }
    // AIRは数字が相手以上なら引き分け、下回れば負け。AIRが勝つことはない。
    final playerAirLoses =
        player.attribute == CardAttribute.air && player.number < cpu.number;
    final cpuAirLoses =
        cpu.attribute == CardAttribute.air && cpu.number < player.number;
    if (playerAirLoses) return BattleOutcome.cpuWin;
    if (cpuAirLoses) return BattleOutcome.playerWin;
    if (player.attribute == CardAttribute.air ||
        cpu.attribute == CardAttribute.air) {
      return BattleOutcome.draw;
    }

    if (_lowKaosBeatsFive(player, cpu)) return BattleOutcome.playerWin;
    if (_lowKaosBeatsFive(cpu, player)) return BattleOutcome.cpuWin;
    if (_kaosFiveLosesToOne(player, cpu)) return BattleOutcome.cpuWin;
    if (_kaosFiveLosesToOne(cpu, player)) return BattleOutcome.playerWin;
    if (_kaosFiveBeatsOtherFive(player, cpu)) {
      return BattleOutcome.playerWin;
    }
    if (_kaosFiveBeatsOtherFive(cpu, player)) return BattleOutcome.cpuWin;

    if (player.attribute == CardAttribute.kaos ||
        cpu.attribute == CardAttribute.kaos) {
      if (player.number > cpu.number) return BattleOutcome.playerWin;
      if (cpu.number > player.number) return BattleOutcome.cpuWin;
      if (player.attribute == CardAttribute.kaos &&
          cpu.attribute != CardAttribute.kaos) {
        return BattleOutcome.cpuWin;
      }
      if (cpu.attribute == CardAttribute.kaos &&
          player.attribute != CardAttribute.kaos) {
        return BattleOutcome.playerWin;
      }
      return BattleOutcome.draw;
    }

    if (player.attribute == cpu.attribute) {
      if (player.number > cpu.number) return BattleOutcome.playerWin;
      if (cpu.number > player.number) return BattleOutcome.cpuWin;
      return BattleOutcome.draw;
    }
    if (_beats[player.attribute] == cpu.attribute) {
      return BattleOutcome.playerWin;
    }
    if (_beats[cpu.attribute] == player.attribute) {
      return BattleOutcome.cpuWin;
    }
    return BattleOutcome.draw;
  }

  static bool _lowKaosBeatsFive(GameCard kaos, GameCard other) =>
      kaos.attribute == CardAttribute.kaos &&
      (kaos.number == 0 || kaos.number == 1) &&
      other.number == 5;

  static bool _kaosFiveLosesToOne(GameCard kaos, GameCard other) =>
      kaos.attribute == CardAttribute.kaos &&
      kaos.number == 5 &&
      other.number == 1;

  static bool _kaosFiveBeatsOtherFive(GameCard kaos, GameCard other) =>
      kaos.attribute == CardAttribute.kaos &&
      kaos.number == 5 &&
      other.number == 5 &&
      other.attribute != CardAttribute.kaos;

  static String _reason(GameCard player, GameCard cpu, BattleOutcome outcome) {
    if ((player.attribute == CardAttribute.kaos &&
            cpu.attribute == CardAttribute.air) ||
        (cpu.attribute == CardAttribute.kaos &&
            player.attribute == CardAttribute.air)) {
      return 'KAOSは数字に関係なくAIRに勝つ';
    }
    if (player.attribute == CardAttribute.air ||
        cpu.attribute == CardAttribute.air) {
      return outcome == BattleOutcome.draw
          ? 'AIRは数字が相手以上なら引き分け'
          : 'AIRは数字が相手を下回ると負け';
    }
    if (player.attribute == CardAttribute.kaos ||
        cpu.attribute == CardAttribute.kaos) {
      return 'KAOSの特殊ルールで判定';
    }
    if (player.attribute == cpu.attribute) {
      return outcome == BattleOutcome.draw
          ? '同じ属性・同じ数字で引き分け'
          : '同じ属性なので大きい数字が勝利';
    }
    return outcome == BattleOutcome.draw
        ? '相性が成立せず引き分け'
        : '${_winnerCard(player, cpu, outcome).attribute.label}の属性相性で勝利';
  }

  static GameCard _winnerCard(
    GameCard player,
    GameCard cpu,
    BattleOutcome outcome,
  ) => outcome == BattleOutcome.playerWin ? player : cpu;
}
