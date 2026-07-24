import 'package:flutter/material.dart';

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
        Text(label, style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(width: 4),
        for (var index = 0; index < maximum; index++)
          Padding(
            padding: const EdgeInsets.only(right: 2),
            child: Icon(
              Icons.square_rounded,
              size: 9,
              color: index < remaining
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).disabledColor,
            ),
          ),
      ],
    );
  }
}
