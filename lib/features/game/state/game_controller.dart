import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maskd_2nd/core/analytics/analytics_event.dart';
import 'package:maskd_2nd/core/analytics/analytics_service.dart';
import 'package:maskd_2nd/features/game/logic/cpu/cpu_public_view.dart';
import 'package:maskd_2nd/features/game/logic/cpu/cpu_strategy.dart';
import 'package:maskd_2nd/features/game/logic/cpu/cpu_strategy_factory.dart';
import 'package:maskd_2nd/features/game/logic/initial_hand_factory.dart';
import 'package:maskd_2nd/features/game/logic/game_engine.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/game/models/game_state.dart';
import 'package:maskd_2nd/features/game/models/player_state.dart';

final gameControllerProvider = NotifierProvider.autoDispose
    .family<GameController, GameState, GameMode>(GameController.new);

class GameController extends Notifier<GameState> {
  GameController(this.mode, {Random? random}) : _random = random ?? Random();

  final GameMode mode;
  final Random _random;
  late CpuStrategy _cpuStrategy;
  late AnalyticsService _analytics;

  @override
  GameState build() {
    _cpuStrategy = CpuStrategyFactory.create(mode, _random);
    _analytics = ref.read(analyticsServiceProvider);
    _analytics.log(
      mode == GameMode.cpuBeginner
          ? AnalyticsEvent.cpuBeginnerStarted
          : AnalyticsEvent.cpuIntermediateStarted,
    );
    final deal = InitialHandFactory.createDeal(_random);
    return GameState(
      mode: mode,
      phase: GamePhase.selectingCard,
      player: PlayerState(hand: deal.player),
      cpu: PlayerState(hand: deal.cpu),
    );
  }

  void selectCard(GameCard card) {
    if (state.phase != GamePhase.selectingCard ||
        state.reselectingSide == PlayerSide.cpu) {
      return;
    }
    if (state.cpu.selectedCard == null) {
      final cpuCard = _cpuStrategy.chooseCard(_publicView());
      state = GameEngine.placeCards(state, playerCard: card, cpuCard: cpuCard);
    } else {
      state = GameEngine.placeCards(state, playerCard: card);
    }
  }

  void chooseAction(PlayerAction action) {
    if (state.phase != GamePhase.selectingAction) return;
    if (action == PlayerAction.retreat && !state.player.canRetreat) return;
    final cpuAction = _cpuStrategy.chooseAction(_publicView());
    state = GameEngine.chooseActions(
      state,
      playerAction: action,
      cpuAction: cpuAction,
    );
    if (action == PlayerAction.retreat) {
      _analytics.log(AnalyticsEvent.retreatUsed, {'side': 'player'});
    }
    if (cpuAction == PlayerAction.retreat) {
      _analytics.log(AnalyticsEvent.retreatUsed, {'side': 'cpu'});
    }
    _continueCpuDecisionIfNeeded();
    // プレイヤーに奇襲がない場合はエンジンが自動で見逃すため、ここで選び直す。
    _reselectCpu();
    _logResolution();
  }

  void decideAmbush(bool useAmbush) {
    if (state.phase != GamePhase.ambushDecision ||
        state.retreatingSide != PlayerSide.cpu) {
      return;
    }
    state = useAmbush
        ? GameEngine.useAmbush(state)
        : GameEngine.declineAmbush(state);
    if (useAmbush) {
      _analytics.log(AnalyticsEvent.ambushUsed, {'side': 'player'});
    } else {
      _reselectCpu();
    }
    _logResolution();
  }

  void nextRound() {
    state = GameEngine.nextRound(state);
  }

  void _continueCpuDecisionIfNeeded() {
    if (state.phase != GamePhase.ambushDecision ||
        state.retreatingSide != PlayerSide.player) {
      return;
    }
    final useAmbush = _cpuStrategy.shouldAmbush(_publicView());
    state = useAmbush
        ? GameEngine.useAmbush(state)
        : GameEngine.declineAmbush(state);
    if (useAmbush) {
      _analytics.log(AnalyticsEvent.ambushUsed, {'side': 'cpu'});
    }
  }

  void _reselectCpu() {
    if (state.phase != GamePhase.selectingCard ||
        state.reselectingSide != PlayerSide.cpu) {
      return;
    }
    final cpuCard = _cpuStrategy.chooseCard(_publicView());
    state = GameEngine.placeCards(state, cpuCard: cpuCard);
  }

  CpuPublicView _publicView() => CpuPublicView(
    cpuHand: List.unmodifiable(state.cpu.hand),
    cpuSelectedCard: state.cpu.selectedCard,
    cpuUsedCards: List.unmodifiable(state.cpu.usedCards),
    playerUsedCards: List.unmodifiable(state.player.usedCards),
    cpuScore: state.cpu.score,
    playerScore: state.player.score,
    cpuRetreats: state.cpu.retreatCardsRemaining,
    cpuAmbushes: state.cpu.ambushCardsRemaining,
    playerRetreats: state.player.retreatCardsRemaining,
    playerAmbushes: state.player.ambushCardsRemaining,
    playerActionHistory: List.unmodifiable(state.player.actionHistory),
    round: state.round,
    // 場に出た後の数字と、公開情報から絞った属性候補だけを渡す。
    playerSelectedNumber: state.player.selectedCard?.number,
    playerCandidates: GameEngine.opponentCandidates(
      state,
      viewer: PlayerSide.cpu,
    ),
  );

  void _logResolution() {
    final result = state.battleResult;
    if (result == null) return;
    _analytics
      ..log(AnalyticsEvent.battleStarted, {'round': state.round})
      ..log(AnalyticsEvent.battleResult, {
        'outcome': result.outcome.name,
        'points': result.pointsAwarded,
      });
    if (state.isFinished) {
      _analytics.log(
        mode == GameMode.cpuBeginner
            ? AnalyticsEvent.cpuBeginnerCompleted
            : AnalyticsEvent.cpuIntermediateCompleted,
        {'outcome': state.finalOutcome?.name},
      );
    }
  }
}
