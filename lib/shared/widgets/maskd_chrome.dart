import 'package:flutter/material.dart';
import 'package:maskd_2nd/app/theme/app_colors.dart';

class MaskdBackground extends StatelessWidget {
  const MaskdBackground({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -.35),
          radius: 1.1,
          colors: [
            Color(0xFF18202A),
            AppColors.backgroundBlue,
            AppColors.background,
          ],
          stops: [0, .48, 1],
        ),
      ),
      child: CustomPaint(painter: const _BackgroundPainter(), child: child),
    );
  }
}

class OrnatePanel extends StatelessWidget {
  const OrnatePanel({
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.onTap,
    this.highlighted = false,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final panel = AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(
          color: highlighted ? AppColors.goldBright : AppColors.goldDark,
          width: highlighted ? 1.3 : .8,
        ),
        boxShadow: highlighted
            ? [
                BoxShadow(
                  color: AppColors.gold.withValues(alpha: .22),
                  blurRadius: 12,
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        foregroundPainter: const _CornerPainter(),
        child: child,
      ),
    );
    if (onTap == null) return panel;
    return Semantics(
      button: true,
      child: InkWell(onTap: onTap, child: panel),
    );
  }
}

class GoldDivider extends StatelessWidget {
  const GoldDivider({this.label, super.key});

  final String? label;

  @override
  Widget build(BuildContext context) {
    final line = Expanded(
      child: Container(height: .7, color: AppColors.goldDark),
    );
    return Row(
      children: [
        line,
        Transform.rotate(
          angle: .785,
          child: Container(
            width: 5,
            height: 5,
            margin: const EdgeInsets.symmetric(horizontal: 7),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.gold),
            ),
          ),
        ),
        if (label != null) ...[
          Text(
            label!,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.gold,
              letterSpacing: 2,
            ),
          ),
          Transform.rotate(
            angle: .785,
            child: Container(
              width: 5,
              height: 5,
              margin: const EdgeInsets.symmetric(horizontal: 7),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.gold),
              ),
            ),
          ),
        ],
        line,
      ],
    );
  }
}

class MaskPortrait extends StatelessWidget {
  const MaskPortrait({
    required this.icon,
    this.size = 56,
    this.tint = AppColors.gold,
    super.key,
  });

  final IconData icon;
  final double size;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            tint.withValues(alpha: .28),
            AppColors.surfaceRaised,
            Colors.black,
          ],
        ),
        border: Border.all(color: AppColors.goldDark),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(icon, size: size * .58, color: tint),
          Positioned(
            left: 3,
            top: 3,
            child: Icon(Icons.diamond_outlined, size: 9, color: tint),
          ),
        ],
      ),
    );
  }
}

class MetalActionButton extends StatelessWidget {
  const MetalActionButton({
    required this.title,
    required this.onPressed,
    this.subtitle,
    this.icon,
    this.danger = false,
    this.compact = false,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool danger;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final edge = danger ? const Color(0xFFA76C6F) : AppColors.gold;
    return Opacity(
      opacity: enabled ? 1 : .42,
      child: Semantics(
        button: true,
        enabled: enabled,
        child: InkWell(
          onTap: onPressed,
          child: Container(
            constraints: BoxConstraints(minHeight: compact ? 42 : 50),
            padding: EdgeInsets.symmetric(
              horizontal: compact ? 10 : 14,
              vertical: compact ? 6 : 8,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: danger
                    ? [const Color(0xFF3C2225), const Color(0xFF1A1214)]
                    : [const Color(0xFF4B4027), const Color(0xFF171713)],
              ),
              border: Border.all(color: enabled ? edge : AppColors.disabled),
              boxShadow: enabled
                  ? [
                      BoxShadow(
                        color: edge.withValues(alpha: .16),
                        blurRadius: 8,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: compact ? 17 : 20, color: edge),
                  const SizedBox(width: 7),
                ],
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppColors.ivory,
                          fontSize: compact ? 13 : 15,
                        ),
                      ),
                      if (subtitle != null)
                        // 2行の説明（残り回数など）を省略せず、幅に収める。
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            subtitle!,
                            textAlign: TextAlign.center,
                            style: Theme.of(
                              context,
                            ).textTheme.labelSmall?.copyWith(fontSize: 9),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  const _BackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.gold.withValues(alpha: .035)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8;
    final center = Offset(size.width / 2, size.height * .44);
    canvas.drawCircle(center, size.width * .42, paint);
    canvas.drawCircle(center, size.width * .32, paint);
    canvas.drawLine(
      Offset(size.width * .08, center.dy),
      Offset(size.width * .92, center.dy),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.gold.withValues(alpha: .7)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    const length = 10.0;
    for (final point in [
      Offset.zero,
      Offset(size.width, 0),
      Offset(0, size.height),
      Offset(size.width, size.height),
    ]) {
      final sx = point.dx == 0 ? 1.0 : -1.0;
      final sy = point.dy == 0 ? 1.0 : -1.0;
      final path = Path()
        ..moveTo(point.dx, point.dy + sy * length)
        ..lineTo(point.dx, point.dy)
        ..lineTo(point.dx + sx * length, point.dy);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
