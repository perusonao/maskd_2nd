import 'package:flutter/material.dart';
import 'package:maskd_2nd/features/game/game_screen.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/tutorial/tutorial_screen.dart';
import 'package:maskd_2nd/shared/layout/portrait_app_frame.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PortraitAppFrame(
      child: Column(
        children: [
          const Spacer(flex: 2),
          const Icon(Icons.theater_comedy, size: 58),
          const SizedBox(height: 10),
          Text('MASKD', style: Theme.of(context).textTheme.displaySmall),
          Text(
            'READ THE MASK',
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(letterSpacing: 3),
          ),
          const Spacer(),
          _ModeButton(
            key: const Key('tutorial-mode'),
            icon: Icons.school_outlined,
            title: 'チュートリアル',
            subtitle: '遊びながら7つの駆け引きを学ぶ',
            onPressed: () => _open(context, const TutorialScreen()),
          ),
          _ModeButton(
            key: const Key('beginner-mode'),
            icon: Icons.shield_outlined,
            title: 'CPU 初級',
            subtitle: '読みやすい鉄壁仮面ゼファ',
            onPressed: () =>
                _open(context, const GameScreen(mode: GameMode.cpuBeginner)),
          ),
          _ModeButton(
            key: const Key('intermediate-mode'),
            icon: Icons.psychology_outlined,
            title: 'CPU 中級',
            subtitle: 'ブラフを操る技巧仮面アルル',
            onPressed: () => _open(
              context,
              const GameScreen(mode: GameMode.cpuIntermediate),
            ),
          ),
          _ModeButton(
            key: const Key('online-mode'),
            icon: Icons.public,
            title: 'オンライン対戦',
            subtitle: '準備中',
            onPressed: () => ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('オンライン対戦は準備中です'))),
          ),
          const Spacer(flex: 2),
          Text('Ver.1.9.0', style: Theme.of(context).textTheme.labelSmall),
        ],
      ),
    );
  }

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: SizedBox(
        width: double.infinity,
        height: 58,
        child: FilledButton.tonal(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          child: Row(
            children: [
              Icon(icon),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
