import 'package:flutter_test/flutter_test.dart';
import 'package:maskd_2nd/features/game/logic/game_engine.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/game/models/game_state.dart';
import 'package:maskd_2nd/features/game/models/player_state.dart';

void main() {
  const playerCard = GameCard(attribute: CardAttribute.sun, number: 4);
  const cpuCard = GameCard(attribute: CardAttribute.moon, number: 5);

  GameState readyState({
    int playerRetreats = 2,
    int cpuRetreats = 2,
    int playerAmbushes = 1,
    int cpuAmbushes = 1,
    List<GameCard> extraPlayer = const [],
    List<GameCard> extraCpu = const [],
  }) {
    return GameState(
      mode: GameMode.cpuBeginner,
      phase: GamePhase.selectingAction,
      player: PlayerState(
        hand: extraPlayer,
        selectedCard: playerCard,
        retreatCardsRemaining: playerRetreats,
        ambushCardsRemaining: playerAmbushes,
      ),
      cpu: PlayerState(
        hand: extraCpu,
        selectedCard: cpuCard,
        retreatCardsRemaining: cpuRetreats,
        ambushCardsRemaining: cpuAmbushes,
      ),
    );
  }

  test('両者決戦で公開、得点加算、使用済み化を行う', () {
    final result = GameEngine.chooseActions(
      readyState(),
      playerAction: PlayerAction.battle,
      cpuAction: PlayerAction.battle,
    );

    expect(result.phase, GamePhase.gameFinished);
    expect(result.battleResult?.outcome, BattleOutcome.playerWin);
    // 最後の1枚どうしなので、得点は2倍。
    expect(result.player.score, 10);
    expect(result.player.usedCards, [playerCard]);
    expect(result.cpu.usedCards, [cpuCard]);
    expect(result.player.selectedCard, isNull);
    expect(result.cpu.selectedCard, isNull);
  });

  test('両者撤退で双方のカードを戻し撤退カードを消費する', () {
    final result = GameEngine.chooseActions(
      readyState(),
      playerAction: PlayerAction.retreat,
      cpuAction: PlayerAction.retreat,
    );

    expect(result.phase, GamePhase.roundResult);
    expect(result.player.retreatCardsRemaining, 1);
    expect(result.cpu.retreatCardsRemaining, 1);
    expect(result.player.hand, contains(playerCard));
    expect(result.cpu.hand, contains(cpuCard));
    expect(result.player.usedCards, isEmpty);
  });

  test('片方撤退と奇襲で双方の特殊カードを消費して強制決戦する', () {
    final pending = GameEngine.chooseActions(
      readyState(),
      playerAction: PlayerAction.retreat,
      cpuAction: PlayerAction.battle,
    );
    final result = GameEngine.useAmbush(pending);

    expect(result.player.retreatCardsRemaining, 1);
    expect(result.cpu.ambushCardsRemaining, 0);
    expect(result.battleResult, isNotNull);
    expect(result.player.usedCards, [playerCard]);
    expect(result.cpu.usedCards, [cpuCard]);
  });

  test('奇襲しない場合は決戦側だけ場に残り撤退側が再選択する', () {
    final pending = GameEngine.chooseActions(
      readyState(),
      playerAction: PlayerAction.battle,
      cpuAction: PlayerAction.retreat,
    );
    final result = GameEngine.declineAmbush(pending);

    expect(result.phase, GamePhase.selectingCard);
    expect(result.reselectingSide, PlayerSide.cpu);
    expect(result.player.selectedCard, playerCard);
    expect(result.cpu.selectedCard, isNull);
    expect(result.cpu.hand, contains(cpuCard));
  });

  test('撤退カード0枚では撤退できない', () {
    expect(
      () => GameEngine.chooseActions(
        readyState(playerRetreats: 0),
        playerAction: PlayerAction.retreat,
        cpuAction: PlayerAction.battle,
      ),
      throwsStateError,
    );
  });

  test('奇襲カード0枚なら奇襲判断を飛ばして再選択へ進む', () {
    final result = GameEngine.chooseActions(
      readyState(playerAmbushes: 0),
      playerAction: PlayerAction.battle,
      cpuAction: PlayerAction.retreat,
    );

    expect(result.phase, GamePhase.selectingCard);
    expect(result.reselectingSide, PlayerSide.cpu);
  });

  test('手札0枚の決戦後にゲーム終了する', () {
    final result = GameEngine.chooseActions(
      readyState(),
      playerAction: PlayerAction.battle,
      cpuAction: PlayerAction.battle,
    );
    expect(result.isFinished, isTrue);
    expect(result.finalOutcome, BattleOutcome.playerWin);
  });

  test('連続撤退後も撤退不能になり決戦で終了できる', () {
    var state = readyState();
    for (var index = 0; index < 2; index++) {
      state = GameEngine.chooseActions(
        state,
        playerAction: PlayerAction.retreat,
        cpuAction: PlayerAction.retreat,
      );
      state = GameEngine.nextRound(state);
      state = GameEngine.placeCards(
        state,
        playerCard: playerCard,
        cpuCard: cpuCard,
      );
    }

    expect(state.player.canRetreat, isFalse);
    expect(state.cpu.canRetreat, isFalse);
    final result = GameEngine.chooseActions(
      state,
      playerAction: PlayerAction.battle,
      cpuAction: PlayerAction.battle,
    );
    expect(result.isFinished, isTrue);
  });

  test('6回の決戦で全カードを使い切りゲームが終了する', () {
    const playerHand = [
      GameCard(attribute: CardAttribute.sun, number: 0),
      GameCard(attribute: CardAttribute.sun, number: 1),
      GameCard(attribute: CardAttribute.sun, number: 2),
      GameCard(attribute: CardAttribute.sun, number: 3),
      GameCard(attribute: CardAttribute.sun, number: 4),
      GameCard(attribute: CardAttribute.sun, number: 5),
    ];
    const cpuHand = [
      GameCard(attribute: CardAttribute.moon, number: 0),
      GameCard(attribute: CardAttribute.moon, number: 1),
      GameCard(attribute: CardAttribute.moon, number: 2),
      GameCard(attribute: CardAttribute.moon, number: 3),
      GameCard(attribute: CardAttribute.moon, number: 4),
      GameCard(attribute: CardAttribute.moon, number: 5),
    ];
    var state = GameState(
      mode: GameMode.cpuBeginner,
      phase: GamePhase.selectingCard,
      player: const PlayerState(hand: playerHand),
      cpu: const PlayerState(hand: cpuHand),
    );

    for (var round = 0; round < 6; round++) {
      state = GameEngine.placeCards(
        state,
        playerCard: state.player.hand.first,
        cpuCard: state.cpu.hand.first,
      );
      state = GameEngine.chooseActions(
        state,
        playerAction: PlayerAction.battle,
        cpuAction: PlayerAction.battle,
      );
      if (round < 5) state = GameEngine.nextRound(state);
    }

    expect(state.isFinished, isTrue);
    expect(state.player.hand, isEmpty);
    expect(state.cpu.hand, isEmpty);
    expect(state.player.usedCards, hasLength(6));
    expect(state.cpu.usedCards, hasLength(6));
  });
}
