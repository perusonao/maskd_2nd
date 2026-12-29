import 'package:maskd_2nd/features/game/logic/battle_rules.dart';
import 'package:maskd_2nd/features/game/logic/deduction.dart';
import 'package:maskd_2nd/features/game/models/battle_result.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/game/models/game_state.dart';
import 'package:maskd_2nd/features/game/models/round_record.dart';

abstract final class GameEngine {
  static GameState placeCards(
    GameState state, {
    GameCard? playerCard,
    GameCard? cpuCard,
  }) {
    var player = state.player;
    var cpu = state.cpu;
    if (playerCard != null) player = player.selectCard(playerCard);
    if (cpuCard != null) cpu = cpu.selectCard(cpuCard);
    if (player.selectedCard == null || cpu.selectedCard == null) {
      return state.copyWith(
        player: player,
        cpu: cpu,
        phase: GamePhase.selectingCard,
      );
    }
    return state.copyWith(
      player: player,
      cpu: cpu,
      phase: GamePhase.selectingAction,
      reselectingSide: null,
      battleResult: null,
      message: '相手の仮面を読み、行動を選んでください',
    );
  }

  static GameState chooseActions(
    GameState state, {
    required PlayerAction playerAction,
    required PlayerAction cpuAction,
  }) {
    if (state.phase != GamePhase.selectingAction) {
      throw StateError('行動を選択できるフェーズではありません');
    }
    if (playerAction == PlayerAction.retreat && !state.player.canRetreat) {
      throw StateError('プレイヤーの撤退カードがありません');
    }
    if (cpuAction == PlayerAction.retreat && !state.cpu.canRetreat) {
      throw StateError('CPUの撤退カードがありません');
    }

    var player = state.player.recordAction(playerAction);
    var cpu = state.cpu.recordAction(cpuAction);
    if (playerAction == PlayerAction.retreat) {
      player = player.copyWith(
        retreatCardsRemaining: player.retreatCardsRemaining - 1,
      );
    }
    if (cpuAction == PlayerAction.retreat) {
      cpu = cpu.copyWith(retreatCardsRemaining: cpu.retreatCardsRemaining - 1);
    }
    var next = state.copyWith(
      player: player,
      cpu: cpu,
      playerAction: playerAction,
      cpuAction: cpuAction,
      cpuRepicked: false,
      phase: GamePhase.retreatResolution,
    );

    if (playerAction == PlayerAction.battle &&
        cpuAction == PlayerAction.battle) {
      return resolveBattle(next);
    }
    if (playerAction == PlayerAction.retreat &&
        cpuAction == PlayerAction.retreat) {
      return _bothRetreat(next);
    }

    final retreatingSide = playerAction == PlayerAction.retreat
        ? PlayerSide.player
        : PlayerSide.cpu;
    final duelist = retreatingSide == PlayerSide.player ? cpu : player;
    if (!duelist.canAmbush) {
      return declineAmbush(next.copyWith(retreatingSide: retreatingSide));
    }
    return next.copyWith(
      phase: GamePhase.ambushDecision,
      retreatingSide: retreatingSide,
      message: retreatingSide == PlayerSide.cpu
          ? '相手が撤退しました。奇襲しますか？'
          : '撤退を選択。相手は奇襲を判断しています',
    );
  }

  static GameState useAmbush(GameState state) {
    if (state.phase != GamePhase.ambushDecision) {
      throw StateError('奇襲を選択できるフェーズではありません');
    }
    final retreating = state.retreatingSide;
    if (retreating == null) throw StateError('撤退した側が不明です');
    var player = state.player;
    var cpu = state.cpu;
    if (retreating == PlayerSide.cpu) {
      if (!player.canAmbush) throw StateError('奇襲カードがありません');
      player = player.copyWith(
        ambushCardsRemaining: player.ambushCardsRemaining - 1,
      );
    } else {
      if (!cpu.canAmbush) throw StateError('奇襲カードがありません');
      cpu = cpu.copyWith(ambushCardsRemaining: cpu.ambushCardsRemaining - 1);
    }
    return resolveBattle(
      state.copyWith(
        player: player,
        cpu: cpu,
        phase: GamePhase.resolvingBattle,
        message: '奇襲！ 強制決戦',
      ),
    );
  }

  static GameState declineAmbush(GameState state) {
    final retreating = state.retreatingSide;
    if (retreating == null) throw StateError('撤退した側が不明です');
    final player = retreating == PlayerSide.player
        ? state.player.returnSelectedCard()
        : state.player;
    final cpu = retreating == PlayerSide.cpu
        ? state.cpu.returnSelectedCard()
        : state.cpu;
    return state.copyWith(
      player: player,
      cpu: cpu,
      phase: GamePhase.selectingCard,
      reselectingSide: retreating,
      retreatingSide: null,
      cpuRepicked: retreating == PlayerSide.cpu,
      message: retreating == PlayerSide.player
          ? 'カードを温存しました。別のカードを選んでください'
          : '相手はカードを選び直しています',
    );
  }

  static GameState resolveBattle(GameState state) {
    final playerCard = state.player.selectedCard;
    final cpuCard = state.cpu.selectedCard;
    if (playerCard == null || cpuCard == null) {
      throw StateError('決戦するカードが揃っていません');
    }
    // どちらも手札が空 = この決戦で試合が終わる最終ラウンド。
    final finished = state.player.hand.isEmpty && state.cpu.hand.isEmpty;
    final result = BattleRules.resolve(
      playerCard: playerCard,
      cpuCard: cpuCard,
      finalRound: finished,
    );
    var player = state.player.useSelectedCard();
    var cpu = state.cpu.useSelectedCard();
    if (result.outcome == BattleOutcome.playerWin) {
      player = player.copyWith(score: player.score + result.pointsAwarded);
    } else if (result.outcome == BattleOutcome.cpuWin) {
      cpu = cpu.copyWith(score: cpu.score + result.pointsAwarded);
    }
    return state.copyWith(
      player: player,
      cpu: cpu,
      phase: finished ? GamePhase.gameFinished : GamePhase.roundResult,
      round: finished ? state.round : state.round + 1,
      playerAction: null,
      cpuAction: null,
      retreatingSide: null,
      reselectingSide: null,
      battleResult: result,
      message: _resultMessage(result),
      history: [
        ...state.history,
        RoundRecord(round: state.round, battle: result),
      ],
    );
  }

  /// [viewer]から見た、相手の場のカードの属性候補（看破）。
  static Set<CardAttribute> opponentCandidates(
    GameState state, {
    required PlayerSide viewer,
  }) {
    final (own, opponent) = viewer == PlayerSide.player
        ? (state.player, state.cpu)
        : (state.cpu, state.player);
    final card = opponent.selectedCard;
    if (card == null) return const {};
    return Deduction.candidates(
      ownDeal: [...own.hand, ?own.selectedCard, ...own.usedCards],
      opponentUsed: opponent.usedCards,
      // 場のカードの数字は公開情報。属性は参照しない。
      number: card.number,
    );
  }

  static GameState nextRound(GameState state) {
    if (state.phase != GamePhase.roundResult) return state;
    return state.copyWith(
      phase: GamePhase.selectingCard,
      battleResult: null,
      message: 'カードを1枚選んでください',
    );
  }

  static GameState _bothRetreat(GameState state) {
    return state.copyWith(
      player: state.player.returnSelectedCard(),
      cpu: state.cpu.returnSelectedCard(),
      phase: GamePhase.roundResult,
      round: state.round + 1,
      playerAction: null,
      cpuAction: null,
      battleResult: null,
      retreatingSide: null,
      message: '両者撤退。カードは手札に戻りました',
      history: [
        ...state.history,
        RoundRecord(round: state.round),
      ],
    );
  }

  static String _resultMessage(BattleResult result) => switch (result.outcome) {
    BattleOutcome.playerWin => 'あなたの勝ち！ +${result.pointsAwarded}点',
    BattleOutcome.cpuWin => 'CPUの勝ち。+${result.pointsAwarded}点',
    BattleOutcome.draw => '引き分け',
  };
}
