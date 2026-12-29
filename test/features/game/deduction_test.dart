import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:maskd_2nd/features/game/logic/deal_rules.dart';
import 'package:maskd_2nd/features/game/logic/deduction.dart';
import 'package:maskd_2nd/features/game/logic/game_engine.dart';
import 'package:maskd_2nd/features/game/logic/initial_hand_factory.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/game/models/game_state.dart';
import 'package:maskd_2nd/features/game/models/player_state.dart';

/// 配札ルール上あり得る手札をすべて列挙する（検算用）。
List<List<GameCard>> _allLegalHands() {
  final hands = <String, List<GameCard>>{};
  void permute(List<CardAttribute> rest, List<CardAttribute> picked) {
    if (rest.isEmpty) {
      hands[picked.join()] = [
        for (var n = 0; n < picked.length; n++)
          GameCard(attribute: picked[n], number: n),
      ];
      return;
    }
    for (var i = 0; i < rest.length; i++) {
      permute([...rest]..removeAt(i), [...picked, rest[i]]);
    }
  }

  for (final extra in DealRules.extraAttributes) {
    permute(DealRules.composition(extra), []);
  }
  return hands.values.toList();
}

void main() {
  test('配札は全属性+基本属性1枚で、両者に同じカードがない', () {
    for (var seed = 0; seed < 500; seed++) {
      final deal = InitialHandFactory.createDeal(Random(seed));
      for (final hand in [deal.player, deal.cpu]) {
        expect(hand.map((c) => c.number), [0, 1, 2, 3, 4, 5]);
        final attributes = hand.map((c) => c.attribute).toList();
        expect(attributes.toSet(), CardAttribute.values.toSet());
        final doubled = attributes.where(
          (a) => attributes.where((b) => a == b).length == 2,
        );
        expect(DealRules.extraAttributes, contains(doubled.first));
      }
      expect(deal.player.toSet().intersection(deal.cpu.toSet()), isEmpty);
    }
  });

  test('候補は全列挙の結果と一致し、実際の属性を必ず含む（AIR/KAOS含む）', () {
    final legal = _allLegalHands();
    final seen = <CardAttribute>{};
    for (var seed = 0; seed < 150; seed++) {
      final random = Random(seed);
      final deal = InitialHandFactory.createDeal(random);
      final order = [...deal.cpu]..shuffle(random);
      for (var used = 0; used < 6; used++) {
        final opponentUsed = order.take(used).toList();
        final consistent = legal.where(
          (hand) =>
              !hand.any(deal.player.contains) &&
              opponentUsed.every(hand.contains),
        );
        for (final actual in order.skip(used)) {
          final candidates = Deduction.candidates(
            ownDeal: deal.player,
            opponentUsed: opponentUsed,
            number: actual.number,
          );
          expect(candidates, contains(actual.attribute));
          expect(candidates, {
            for (final hand in consistent) hand[actual.number].attribute,
          }, reason: 'seed $seed used $used number ${actual.number}');
          if (candidates.length == 1) seen.add(candidates.single);
        }
      }
    }
    // AIR/KAOSを含むどの属性も看破に到達し得る。
    expect(seen, CardAttribute.values.toSet());
  });

  test('自分の同じ数字の属性は候補から外れる', () {
    final deal = InitialHandFactory.createDeal(Random(1));
    for (final own in deal.player) {
      expect(
        Deduction.candidates(
          ownDeal: deal.player,
          opponentUsed: const [],
          number: own.number,
        ),
        isNot(contains(own.attribute)),
      );
    }
  });

  test('相手の伏せカードの属性が違っても、公開情報が同じなら候補は同じ', () {
    const own = [
      GameCard(attribute: CardAttribute.sun, number: 0),
      GameCard(attribute: CardAttribute.moon, number: 1),
      GameCard(attribute: CardAttribute.dark, number: 2),
      GameCard(attribute: CardAttribute.air, number: 3),
      GameCard(attribute: CardAttribute.kaos, number: 4),
      GameCard(attribute: CardAttribute.sun, number: 5),
    ];
    Set<CardAttribute> viewFor(CardAttribute hidden) =>
        GameEngine.opponentCandidates(
          GameState(
            mode: GameMode.cpuBeginner,
            phase: GamePhase.selectingAction,
            player: PlayerState(
              hand: const [],
              selectedCard: GameCard(attribute: hidden, number: 3),
            ),
            cpu: const PlayerState(hand: own),
          ),
          viewer: PlayerSide.cpu,
        );
    expect(viewFor(CardAttribute.sun), viewFor(CardAttribute.kaos));
    expect(viewFor(CardAttribute.sun), isNot(contains(CardAttribute.air)));
  });

  group('最終ラウンド', () {
    GameState state({List<GameCard> rest = const []}) => GameState(
      mode: GameMode.cpuBeginner,
      phase: GamePhase.selectingAction,
      round: 6,
      player: PlayerState(
        hand: rest,
        selectedCard: const GameCard(attribute: CardAttribute.sun, number: 4),
      ),
      cpu: PlayerState(
        hand: rest,
        selectedCard: const GameCard(attribute: CardAttribute.moon, number: 5),
      ),
    );

    GameState battle(GameState s) => GameEngine.chooseActions(
      s,
      playerAction: PlayerAction.battle,
      cpuAction: PlayerAction.battle,
    );

    test('最後の1枚の決戦は得点2倍で、理由文と記録に残る', () {
      expect(state().isFinalRound, isTrue);
      final result = battle(state());
      expect(result.player.score, 10);
      expect(result.battleResult!.doubled, isTrue);
      expect(result.battleResult!.reason, endsWith('（最終ラウンド2倍）'));
      expect(result.history.single.round, 6);
      expect(result.history.single.battle, result.battleResult);
    });

    test('手札が残るラウンドは等倍', () {
      final s = state(
        rest: const [GameCard(attribute: CardAttribute.dark, number: 1)],
      );
      expect(s.isFinalRound, isFalse);
      final result = battle(s);
      expect(result.player.score, 5);
      expect(result.battleResult!.doubled, isFalse);
    });

    test('両者撤退も内訳に記録する', () {
      final result = GameEngine.chooseActions(
        state(),
        playerAction: PlayerAction.retreat,
        cpuAction: PlayerAction.retreat,
      );
      expect(result.history.single.battle, isNull);
      expect(result.isFinalRound, isTrue);
    });
  });
}
