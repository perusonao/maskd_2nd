import 'package:flutter/material.dart';
import 'package:maskd_2nd/features/game/game_screen.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/tutorial/tutorial_screen.dart';
import 'package:maskd_2nd/shared/layout/portrait_app_frame.dart';
import 'package:maskd_2nd/app/theme/app_colors.dart';
import 'package:maskd_2nd/shared/widgets/maskd_chrome.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PortraitAppFrame(
      padding: EdgeInsets.zero,
      child: MaskdBackground(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          child: Column(
            children: [
              const _HomeHeader(),
              const SizedBox(height: 8),
              const GoldDivider(label: 'CHOOSE YOUR MASK'),
              const SizedBox(height: 8),
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: _ModeButton(
                        key: const Key('tutorial-mode'),
                        icon: Icons.theater_comedy_outlined,
                        title: 'チュートリアル',
                        label: 'ルールを体験する',
                        description: '決戦・撤退・奇襲を\n7つの訓練で学ぶ',
                        recommended: true,
                        onPressed: () => _open(context, const TutorialScreen()),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Expanded(
                      child: _ModeButton(
                        key: const Key('beginner-mode'),
                        icon: Icons.shield_outlined,
                        title: '鉄壁仮面ゼファ',
                        label: 'CPU 初級  •  推理入門',
                        description: '癖を読む\n慎重なゼファの行動パターンを見抜け',
                        onPressed: () => _open(
                          context,
                          const GameScreen(mode: GameMode.cpuBeginner),
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Expanded(
                      child: _ModeButton(
                        key: const Key('intermediate-mode'),
                        icon: Icons.auto_awesome_outlined,
                        title: '技巧仮面アルル',
                        label: 'CPU 中級  •  心理戦',
                        description: 'ブラフを読む\n嘘と本気を見極め、行動の裏を読め',
                        onPressed: () => _open(
                          context,
                          const GameScreen(mode: GameMode.cpuIntermediate),
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Expanded(
                      child: _ModeButton(
                        key: const Key('online-mode'),
                        icon: Icons.public,
                        title: 'オンライン対戦',
                        label: '人間を読む  •  準備中',
                        description: '決まった攻略法のない\n本物の心理戦',
                        onPressed: () =>
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('オンライン対戦は準備中です')),
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 7),
              Text(
                'Ver.1.9.0  •  THE DUEL OF MASKS',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.goldDark,
                  fontSize: 9,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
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
    required this.label,
    required this.description,
    required this.onPressed,
    this.recommended = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String label;
  final String description;
  final VoidCallback onPressed;
  final bool recommended;

  @override
  Widget build(BuildContext context) {
    return OrnatePanel(
      onTap: onPressed,
      padding: EdgeInsets.zero,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.all(7),
            child: MaskPortrait(icon: icon, size: 58),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        // 狭い端末でも省略せず、縮小して全文を見せる。
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            title,
                            maxLines: 1,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                      ),
                      if (recommended) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: AppColors.gold),
                          ),
                          child: const Text(
                            'まずはここから',
                            style: TextStyle(
                              color: AppColors.goldBright,
                              fontSize: 8,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.gold,
                      fontSize: 9,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(fontSize: 10),
                  ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 9),
            child: Icon(Icons.chevron_right, color: AppColors.gold, size: 20),
          ),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 106,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.theater_comedy, size: 34, color: AppColors.gold),
          Text(
            'MASKD',
            style: Theme.of(
              context,
            ).textTheme.displaySmall?.copyWith(fontSize: 30),
          ),
          Text(
            'READ THE MASK',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.gold,
              fontSize: 9,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '「仮面の下に、真実はない。」',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(fontSize: 10),
          ),
        ],
      ),
    );
  }
}
