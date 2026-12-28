import 'package:flutter/material.dart';
import 'package:maskd_2nd/features/game/models/player_state.dart';
import 'package:maskd_2nd/features/game/widgets/game_card_widget.dart';
import 'package:maskd_2nd/features/game/widgets/special_card_indicator.dart';
import 'package:maskd_2nd/app/theme/app_colors.dart';
import 'package:maskd_2nd/shared/widgets/maskd_chrome.dart';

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
    return OrnatePanel(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: const TextStyle(
                    color: AppColors.ivory,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
              if (showHandCount)
                Text(
                  '手札 ${state.hand.length}',
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(fontSize: 9),
                ),
              const SizedBox(width: 10),
              Text(
                '${state.score} POINT',
                style: const TextStyle(
                  color: AppColors.goldBright,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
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
              const SizedBox(width: 4),
              // 使用済みが増えても幅に収まるように縮小する。
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (state.usedCards.isNotEmpty) ...[
                        const Text(
                          '使用済み',
                          key: Key('used-cards-label'),
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 8,
                          ),
                        ),
                        ...state.usedCards
                            .take(6)
                            .map(
                              (card) => Padding(
                                padding: const EdgeInsets.only(left: 2),
                                child: SizedBox(
                                  width: 21,
                                  height: 28,
                                  child: FittedBox(
                                    child: GameCardWidget(
                                      card: card,
                                      compact: true,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
