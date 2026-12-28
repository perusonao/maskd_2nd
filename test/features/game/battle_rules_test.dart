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

    BattleOutcome judge(CardAttribute p, int pn, CardAttribute c, int cn) =>
        BattleRules.resolve(
          playerCard: card(attribute: p, number: pn),
          cpuCard: card(attribute: c, number: cn),
        ).outcome;

    const air = CardAttribute.air;
    const kaos = CardAttribute.kaos;
    const others = [CardAttribute.sun, CardAttribute.moon, CardAttribute.dark];

    test('AIRは数字が相手以上なら引き分け、下回れば負け（両側・全数字）', () {
      for (final other in others) {
        for (var a = 0; a <= 5; a++) {
          for (var o = 0; o <= 5; o++) {
            expect(
              judge(air, a, other, o),
              a >= o ? BattleOutcome.draw : BattleOutcome.cpuWin,
              reason: 'AIR $a vs ${other.label} $o',
            );
            expect(
              judge(other, o, air, a),
              a >= o ? BattleOutcome.draw : BattleOutcome.playerWin,
              reason: '${other.label} $o vs AIR $a',
            );
          }
        }
      }
    });

    test('AIR同士は小さい数字が負け、同数は引き分け', () {
      expect(judge(air, 3, air, 3), BattleOutcome.draw);
      expect(judge(air, 2, air, 3), BattleOutcome.cpuWin);
      expect(judge(air, 3, air, 2), BattleOutcome.playerWin);
    });

    test('KAOSは数字に関係なくAIRに勝つ', () {
      for (var k = 0; k <= 5; k++) {
        for (var a = 0; a <= 5; a++) {
          expect(judge(kaos, k, air, a), BattleOutcome.playerWin);
          expect(judge(air, a, kaos, k), BattleOutcome.cpuWin);
        }
      }
    });

    test('AIRの負けは得点と理由文に反映される', () {
      final lost = BattleRules.resolve(
        playerCard: card(attribute: air, number: 2),
        cpuCard: card(attribute: CardAttribute.sun, number: 3),
      );
      expect(lost.pointsAwarded, 2);
      expect(lost.reason, 'AIRは数字が相手を下回ると負け');
      final drawn = BattleRules.resolve(
        playerCard: card(attribute: air, number: 3),
        cpuCard: card(attribute: CardAttribute.sun, number: 3),
      );
      expect(drawn.pointsAwarded, 0);
      expect(drawn.reason, 'AIRは数字が相手以上なら引き分け');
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
