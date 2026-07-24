import 'package:flutter/material.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';

class GameCardWidget extends StatelessWidget {
  const GameCardWidget({
    required this.card,
    this.faceDown = false,
    this.compact = false,
    this.selected = false,
    this.onTap,
    super.key,
  });

  final GameCard? card;
  final bool faceDown;
  final bool compact;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final width = compact ? 38.0 : 58.0;
    final height = compact ? 50.0 : 82.0;
    final attribute = card?.attribute;
    final color = attribute == null ? Colors.blueGrey : _color(attribute);

    return Semantics(
      button: onTap != null,
      label: faceDown
          ? '裏向きのカード'
          : '${attribute?.label ?? ''} ${card?.number ?? ''}',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: faceDown ? const Color(0xFF282B35) : color.withAlpha(40),
            borderRadius: BorderRadius.circular(compact ? 6 : 10),
            border: Border.all(
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : color.withAlpha(210),
              width: selected ? 2.5 : 1.2,
            ),
            boxShadow: selected
                ? [BoxShadow(color: color.withAlpha(100), blurRadius: 8)]
                : null,
          ),
          child: faceDown
              ? const Center(child: Icon(Icons.theater_comedy, size: 25))
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      attribute?.label ?? '—',
                      style: TextStyle(
                        color: color,
                        fontSize: compact ? 7 : 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${card?.number ?? ''}',
                      style: TextStyle(
                        color: color,
                        fontSize: compact ? 18 : 30,
                        height: 1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Color _color(CardAttribute attribute) => switch (attribute) {
    CardAttribute.sun => const Color(0xFFF2B544),
    CardAttribute.moon => const Color(0xFF9DBBE0),
    CardAttribute.dark => const Color(0xFFB184D5),
    CardAttribute.air => const Color(0xFF78D3AC),
    CardAttribute.kaos => const Color(0xFFE06872),
  };
}
