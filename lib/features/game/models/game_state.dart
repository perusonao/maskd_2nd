import 'package:maskd_2nd/features/game/models/battle_result.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/game/models/player_state.dart';
import 'package:maskd_2nd/features/game/models/round_record.dart';

const _unset = Object();

class GameState {
  const GameState({
    required this.mode,
    required this.phase,
    required this.player,
    required this.cpu,
    this.round = 1,
    this.playerAction,
    this.cpuAction,
    this.reselectingSide,
    this.retreatingSide,
    this.battleResult,
    this.message = 'カードを1枚選んでください',
    this.history = const [],
    this.cpuRepicked = false,
  });

  final GameMode mode;
  final GamePhase phase;
  final PlayerState player;
  final PlayerState cpu;
  final int round;
  final PlayerAction? playerAction;
  final PlayerAction? cpuAction;
  final PlayerSide? reselectingSide;
  final PlayerSide? retreatingSide;
  final BattleResult? battleResult;
  final String message;
  final List<RoundRecord> history;

  /// 直前に相手が撤退して選び直したか（画面の案内用）。
  final bool cpuRepicked;

  /// 両者が最後の1枚で戦うラウンド。決戦の得点が2倍になる。
  bool get isFinalRound =>
      !isFinished && _cardsLeft(player) == 1 && _cardsLeft(cpu) == 1;

  static int _cardsLeft(PlayerState side) =>
      side.hand.length + (side.selectedCard == null ? 0 : 1);

  bool get isFinished => phase == GamePhase.gameFinished;

  BattleOutcome? get finalOutcome {
    if (!isFinished) return null;
    if (player.score > cpu.score) return BattleOutcome.playerWin;
    if (cpu.score > player.score) return BattleOutcome.cpuWin;
    return BattleOutcome.draw;
  }

  GameState copyWith({
    GamePhase? phase,
    PlayerState? player,
    PlayerState? cpu,
    int? round,
    Object? playerAction = _unset,
    Object? cpuAction = _unset,
    Object? reselectingSide = _unset,
    Object? retreatingSide = _unset,
    Object? battleResult = _unset,
    String? message,
    List<RoundRecord>? history,
    bool? cpuRepicked,
  }) {
    return GameState(
      mode: mode,
      phase: phase ?? this.phase,
      player: player ?? this.player,
      cpu: cpu ?? this.cpu,
      round: round ?? this.round,
      playerAction: identical(playerAction, _unset)
          ? this.playerAction
          : playerAction as PlayerAction?,
      cpuAction: identical(cpuAction, _unset)
          ? this.cpuAction
          : cpuAction as PlayerAction?,
      reselectingSide: identical(reselectingSide, _unset)
          ? this.reselectingSide
          : reselectingSide as PlayerSide?,
      retreatingSide: identical(retreatingSide, _unset)
          ? this.retreatingSide
          : retreatingSide as PlayerSide?,
      battleResult: identical(battleResult, _unset)
          ? this.battleResult
          : battleResult as BattleResult?,
      message: message ?? this.message,
      history: history ?? this.history,
      cpuRepicked: cpuRepicked ?? this.cpuRepicked,
    );
  }
}
