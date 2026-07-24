import 'package:flutter/material.dart';
import 'package:maskd_2nd/features/game/models/player_state.dart';
import 'package:maskd_2nd/features/game/widgets/game_card_widget.dart';
import 'package:maskd_2nd/features/game/widgets/special_card_indicator.dart';

class PlayerSummary extends StatelessWidget {
  const PlayerSummary({
    required this.name,
    required this.state,
    required this.showHandCount,
    super.key,
  });

  final String name;
  final PlayerState state;
  final bool showHandCount;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                if (showHandCount) Text('手札 ${state.hand.length}'),
                const SizedBox(width: 10),
                Text(
                  '${state.score}点',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Row(
              children: [
                SpecialCardIndicator(
                  label: '撤退',
                  remaining: state.retreatCardsRemaining,
                  maximum: 2,
                ),
                const SizedBox(width: 10),
                SpecialCardIndicator(
                  label: '奇襲',
                  remaining: state.ambushCardsRemaining,
                  maximum: 1,
                ),
                const Spacer(),
                if (state.usedCards.isNotEmpty)
                  ...state.usedCards
                      .take(6)
                      .map(
                        (card) => Padding(
                          padding: const EdgeInsets.only(left: 2),
                          child: SizedBox(
                            width: 21,
                            height: 28,
                            child: FittedBox(
                              child: GameCardWidget(card: card, compact: true),
                            ),
                          ),
                        ),
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
