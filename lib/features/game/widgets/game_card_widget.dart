import 'package:flutter/material.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/app/theme/app_colors.dart';

class GameCardWidget extends StatelessWidget {
  const GameCardWidget({
    required this.card,
    this.faceDown = false,
    this.showNumber = false,
    this.compact = false,
    this.selected = false,
    this.onTap,
    super.key,
  });

  final GameCard? card;
  final bool faceDown;

  /// 裏向きでも数字だけを公開する（属性は隠す）。
  final bool showNumber;
  final bool compact;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final width = compact ? 38.0 : 62.0;
    final height = compact ? 50.0 : 86.0;
    final attribute = card?.attribute;
    final color = attribute == null
        ? Colors.blueGrey
        : attributeColor(attribute);

    return Semantics(
      button: onTap != null,
      label: faceDown
          ? (showNumber && card != null
                ? '属性が隠れたカード 数字 ${card!.number}'
                : '裏向きのカード')
          : '${attribute?.label ?? ''} ${card?.number ?? ''}'
                '${attribute == CardAttribute.air ? ' 数字が相手以上なら引き分け、下回れば負け' : ''}',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: width,
          height: height,
          decoration: BoxDecoration(
            gradient: faceDown
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF252A33), Color(0xFF090B0E)],
                  )
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      color.withValues(alpha: .24),
                      AppColors.background,
                    ],
                  ),
            border: Border.all(
              color: selected
                  ? AppColors.goldBright
                  : faceDown
                  ? AppColors.goldDark
                  : color.withAlpha(210),
              width: selected ? 2 : 1,
            ),
            boxShadow: selected
                ? [BoxShadow(color: color.withAlpha(100), blurRadius: 8)]
                : null,
          ),
          child: CustomPaint(
            foregroundPainter: _CardFramePainter(
              color: faceDown ? AppColors.goldDark : color,
            ),
            child: faceDown && showNumber && card != null
                ? _hiddenWithNumber()
                : faceDown
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.theater_comedy,
                          size: compact ? 20 : 28,
                          color: AppColors.gold,
                        ),
                        if (!compact)
                          const Text(
                            'MASKD',
                            style: TextStyle(
                              color: AppColors.goldDark,
                              fontSize: 7,
                              letterSpacing: 1,
                            ),
                          ),
                      ],
                    ),
                  )
                // 文字拡大時もはみ出さないように全体を縮小する。
                : Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            attributeIcon(attribute),
                            color: color,
                            size: compact ? 10 : 14,
                          ),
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
                          if (attribute == CardAttribute.air)
                            Text(
                              '以上で引分',
                              key: const Key('air-card-note'),
                              style: TextStyle(
                                color: color,
                                fontSize: compact ? 6 : 8,
                                height: 1.1,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _hiddenWithNumber() => Center(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.theater_comedy,
            size: compact ? 16 : 26,
            color: AppColors.gold,
          ),
          Text(
            '${card!.number}',
            key: const Key('hidden-card-number'),
            style: TextStyle(
              color: AppColors.ivory,
              fontSize: compact ? 22 : 34,
              height: 1.1,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    ),
  );

  static Color attributeColor(CardAttribute attribute) => switch (attribute) {
    CardAttribute.sun => const Color(0xFFF2B544),
    CardAttribute.moon => const Color(0xFF9DBBE0),
    CardAttribute.dark => const Color(0xFFB184D5),
    CardAttribute.air => const Color(0xFF78D3AC),
    CardAttribute.kaos => const Color(0xFFE06872),
  };

  static IconData attributeIcon(CardAttribute? attribute) =>
      switch (attribute) {
        CardAttribute.sun => Icons.wb_sunny_outlined,
        CardAttribute.moon => Icons.nightlight_outlined,
        CardAttribute.dark => Icons.blur_on,
        CardAttribute.air => Icons.air,
        CardAttribute.kaos => Icons.change_history,
        _ => Icons.theater_comedy_outlined,
      };
}

class _CardFramePainter extends CustomPainter {
  const _CardFramePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: .65)
      ..strokeWidth = .7
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(size.width * .28, 3)
      ..lineTo(size.width * .72, 3)
      ..moveTo(size.width * .28, size.height - 3)
      ..lineTo(size.width * .72, size.height - 3)
      ..moveTo(3, size.height * .28)
      ..lineTo(3, size.height * .72)
      ..moveTo(size.width - 3, size.height * .28)
      ..lineTo(size.width - 3, size.height * .72);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CardFramePainter oldDelegate) =>
      color != oldDelegate.color;
}
