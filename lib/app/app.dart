import 'package:flutter/material.dart';
import 'package:maskd_2nd/app/theme/app_theme.dart';
import 'package:maskd_2nd/features/home/home_screen.dart';

class MaskdApp extends StatelessWidget {
  const MaskdApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MASKD',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        minScaleFactor: 0.85,
        maxScaleFactor: 1.25,
        child: child!,
      ),
      home: const HomeScreen(),
    );
  }
}
