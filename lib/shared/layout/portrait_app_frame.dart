import 'package:flutter/material.dart';
import 'package:maskd_2nd/core/constants/app_dimensions.dart';
import 'package:maskd_2nd/app/theme/app_colors.dart';

/// Provides the common viewport used by every MASKD screen.
///
/// On phones it fills the available width. On wider browsers it keeps the
/// content at a phone-sized width and centers it without requiring scrolling.
class PortraitAppFrame extends StatelessWidget {
  const PortraitAppFrame({
    required this.child,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppDimensions.horizontalPadding,
      vertical: AppDimensions.verticalPadding,
    ),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            key: const Key('portrait-app-frame'),
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.maxContentWidth,
            ),
            child: SizedBox.expand(
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    );
  }
}
