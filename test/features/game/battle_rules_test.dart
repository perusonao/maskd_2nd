import 'package:flutter_test/flutter_test.dart';
import 'package:maskd_2nd/features/game/logic/battle_rules.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';

void main() {
  const card = GameCard.new;

  group('BattleRules', () {
    test('SUN / MOON / DARKは三すくみで判定する', () {
      expect(
        BattleRules.resolve(
          playerCard: card(attribute: CardAttribute.sun, number: 0),
          cpuCard: card(attribute: CardAttribute.moon, number: 5),
        ).outcome,
        BattleOutcome.playerWin,
      );
      expect(
        BattleRules.resolve(
          playerCard: card(attribute: CardAttribute.moon, number: 0),
          cpuCard: card(attribute: CardAttribute.dark, number: 5),
        ).outcome,
        BattleOutcome.playerWin,
      );
      expect(
        BattleRules.resolve(
          playerCard: card(attribute: CardAttribute.dark, number: 0),
          cpuCard: card(attribute: CardAttribute.sun, number: 5),
        ).outcome,
        BattleOutcome.playerWin,
      );
    });

    test('同属性は数字が大きい方が勝つ', () {
      final result = BattleRules.resolve(
        playerCard: card(attribute: CardAttribute.sun, number: 2),
        cpuCard: card(attribute: CardAttribute.sun, number: 5),
      );
      expect(result.outcome, BattleOutcome.cpuWin);
      expect(result.pointsAwarded, 2);
    });

    test('AIRはKAOS以外と引き分け、KAOSはAIRに勝つ', () {
      expect(
        BattleRules.resolve(
          playerCard: card(attribute: CardAttribute.air, number: 5),
          cpuCard: card(attribute: CardAttribute.sun, number: 0),
        ).outcome,
        BattleOutcome.draw,
      );
      expect(
        BattleRules.resolve(
          playerCard: card(attribute: CardAttribute.kaos, number: 0),
          cpuCard: card(attribute: CardAttribute.air, number: 5),
        ).outcome,
        BattleOutcome.playerWin,
      );
    });

    test('KAOS 0/1は5に勝ち、KAOS 5は1に負ける', () {
      expect(
        BattleRules.resolve(
          playerCard: card(attribute: CardAttribute.kaos, number: 1),
          cpuCard: card(attribute: CardAttribute.moon, number: 5),
        ).outcome,
        BattleOutcome.playerWin,
      );
      expect(
        BattleRules.resolve(
          playerCard: card(attribute: CardAttribute.kaos, number: 5),
          cpuCard: card(attribute: CardAttribute.moon, number: 1),
        ).outcome,
        BattleOutcome.cpuWin,
      );
    });

    test('完全同値は引き分け', () {
      expect(
        BattleRules.resolve(
          playerCard: card(attribute: CardAttribute.dark, number: 3),
          cpuCard: card(attribute: CardAttribute.dark, number: 3),
        ).outcome,
        BattleOutcome.draw,
      );
    });
  });
}
