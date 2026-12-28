import 'package:flutter/material.dart';
import 'package:maskd_2nd/app/theme/app_colors.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/widgets/game_card_widget.dart';

/// 相手の伏せカードの属性候補。1つに絞れたら「看破」を表示する。
class CandidateBadge extends StatelessWidget {
  const CandidateBadge({required this.candidates, super.key});

  final Set<CardAttribute> candidates;

  @override
  Widget build(BuildContext context) {
    final solved = candidates.length == 1;
    final ordered = CardAttribute.values.where(candidates.contains);
    return Semantics(
      label:
          '${solved ? '看破' : '属性の候補'} '
          '${ordered.map((attribute) => attribute.label).join(' ')}',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            solved ? '看破！' : '候補',
            key: const Key('candidate-title'),
            style: TextStyle(
              color: solved ? AppColors.goldBright : AppColors.textMuted,
              fontSize: solved ? 11 : 9,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          SizedBox(
            width: 66,
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 4,
              runSpacing: 2,
              children: [
                for (final attribute in ordered)
                  Icon(
                    GameCardWidget.attributeIcon(attribute),
                    key: Key('candidate-${attribute.name}'),
                    color: GameCardWidget.attributeColor(attribute),
                    size: solved ? 18 : 14,
                  ),
              ],
            ),
          ),
          if (solved)
            Text(
              ordered.single.label,
              style: TextStyle(
                color: GameCardWidget.attributeColor(ordered.single),
                fontSize: 9,
                fontWeight: FontWeight.w800,
              ),
            ),
        ],
      ),
    );
  }
}
