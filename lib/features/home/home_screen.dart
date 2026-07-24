import 'package:flutter/material.dart';
import 'package:maskd_2nd/shared/layout/portrait_app_frame.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PortraitAppFrame(
      child: Center(
        child: Text('MASKD', style: Theme.of(context).textTheme.displaySmall),
      ),
    );
  }
}
