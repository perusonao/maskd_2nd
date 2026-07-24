import 'package:flutter/material.dart';
import 'package:maskd_2nd/app/theme/app_colors.dart';

class SpecialCardIndicator extends StatelessWidget {
  const SpecialCardIndicator({
    required this.label,
    required this.remaining,
    required this.maximum,
    super.key,
  });

  final String label;
  final int remaining;
  final int maximum;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          label == '撤退' ? Icons.smoke_free_outlined : Icons.flash_on,
          size: 12,
          color: AppColors.textMuted,
        ),
        const SizedBox(width: 3),
        Text(
          '$label ×$remaining',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 9),
        ),
        const SizedBox(width: 4),
        for (var index = 0; index < maximum; index++)
          Padding(
            padding: const EdgeInsets.only(right: 2),
            child: Icon(
              Icons.diamond,
              size: 7,
              color: index < remaining ? AppColors.gold : AppColors.disabled,
            ),
          ),
      ],
    );
  }
}
