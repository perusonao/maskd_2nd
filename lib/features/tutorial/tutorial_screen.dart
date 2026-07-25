import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maskd_2nd/app/theme/app_colors.dart';
import 'package:maskd_2nd/features/game/game_screen.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/game/widgets/game_card_widget.dart';
import 'package:maskd_2nd/features/tutorial/tutorial_controller.dart';
import 'package:maskd_2nd/features/tutorial/tutorial_state.dart';
import 'package:maskd_2nd/shared/layout/portrait_app_frame.dart';
import 'package:maskd_2nd/shared/widgets/maskd_chrome.dart';

class TutorialScreen extends ConsumerWidget {
  const TutorialScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tutorialControllerProvider);
    final controller = ref.read(tutorialControllerProvider.notifier);
    if (state.step == TutorialStep.completed) {
      return _TutorialCompleted(
        onBeginner: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => const GameScreen(mode: GameMode.cpuBeginner),
          ),
        ),
      );
    }

    return PortraitAppFrame(
      padding: EdgeInsets.zero,
      child: MaskdBackground(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 9),
          child: Column(
            children: [
              _TrainingHeader(
                lesson: state.lesson,
                onClose: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 7),
              Text(
                _trialOrdinal(state.lesson),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.gold,
                  letterSpacing: 2,
                ),
              ),
              Text(
                _trialTitle(state.lesson),
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontSize: 19),
              ),
              Text(
                state.title,
                style: Theme.of(
                  context,
                ).textTheme.labelSmall?.copyWith(fontSize: 10),
              ),
              const SizedBox(height: 5),
              OrnatePanel(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    children: [
                      Text(
                        _stepLabel(state),
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                        ),
                      ),
                      Text(
                        state.prompt,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 7),
              Expanded(flex: 5, child: _TutorialDuel(state: state)),
              const SizedBox(height: 6),
              Expanded(
                flex: 3,
                child: _TutorialControls(state: state, controller: controller),
              ),
              if (state.lesson == 7 && state.step != TutorialStep.result)
                TextButton.icon(
                  onPressed: () => _showHint(context, controller.hint),
                  icon: const Icon(
                    Icons.visibility_outlined,
                    size: 16,
                    color: AppColors.gold,
                  ),
                  label: const Text(
                    'ヒント',
                    style: TextStyle(color: AppColors.gold),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHint(BuildContext context, String hint) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surfaceRaised,
        shape: const BeveledRectangleBorder(),
        title: const Text('仮面を読むヒント'),
        content: Text(hint),
      ),
    );
  }
}

class _TrainingHeader extends StatelessWidget {
  const _TrainingHeader({required this.lesson, required this.onClose});

  final int lesson;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            SizedBox(
              width: 36,
              height: 36,
              child: IconButton(
                tooltip: '閉じる',
                padding: EdgeInsets.zero,
                onPressed: onClose,
                icon: const Icon(
                  Icons.close,
                  color: AppColors.textMuted,
                  size: 19,
                ),
              ),
            ),
            Expanded(
              child: Text(
                'TRAINING $lesson/7',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: AppColors.goldBright,
                  letterSpacing: 2.5,
                ),
              ),
            ),
            const SizedBox(width: 36),
          ],
        ),
        Row(
          children: List.generate(
            7,
            (index) => Expanded(
              child: Container(
                height: 3,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                color: index < lesson
                    ? AppColors.gold
                    : AppColors.goldDark.withValues(alpha: .35),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _TutorialDuel extends StatelessWidget {
  const _TutorialDuel({required this.state});

  final TutorialState state;

  @override
  Widget build(BuildContext context) {
    final revealed =
        state.result != null || state.step == TutorialStep.chooseAmbush;
    return OrnatePanel(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(
            '訓練官',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.gold,
              letterSpacing: 1.2,
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            ),
            child: GameCardWidget(
              key: ValueKey('cpu-${state.cpuCard}-$revealed'),
              card: state.cpuCard,
              faceDown: !revealed,
              compact: true,
            ),
          ),
          const _VsMark(),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            transitionBuilder: (child, animation) => SlideTransition(
              position: Tween(
                begin: const Offset(0, .35),
                end: Offset.zero,
              ).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: GameCardWidget(
              key: ValueKey(
                'player-${state.selectedCard}-${state.cardReturned}',
              ),
              card: state.selectedCard,
              faceDown:
                  state.selectedCard != null &&
                  state.result == null &&
                  !state.cardReturned,
              compact: true,
            ),
          ),
          Text(
            'あなた',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.gold,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _VsMark extends StatelessWidget {
  const _VsMark();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.goldDark)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            'VS',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.goldBright,
              fontSize: 16,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.goldDark)),
      ],
    );
  }
}

class _TutorialControls extends StatelessWidget {
  const _TutorialControls({required this.state, required this.controller});

  final TutorialState state;
  final TutorialController controller;

  @override
  Widget build(BuildContext context) {
    if (state.step == TutorialStep.chooseCard) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '手札',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.gold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: state.playerCards
                .map(
                  (card) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: GameCardWidget(
                      card: card,
                      compact: true,
                      onTap: () => controller.selectCard(card),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      );
    }
    if (state.step == TutorialStep.chooseRetreat) {
      return Center(
        child: SizedBox(
          width: double.infinity,
          child: MetalActionButton(
            title: '撤退する',
            subtitle: 'カードを手札に戻して温存\n残り ×${state.retreatsRemaining}',
            icon: Icons.smoke_free_outlined,
            danger: true,
            onPressed: controller.retreat,
          ),
        ),
      );
    }
    if (state.step == TutorialStep.chooseAction) {
      return Center(
        child: Row(
          children: [
            Expanded(
              child: MetalActionButton(
                title: '決戦',
                subtitle: 'カードを公開して勝負\n勝てば相手の数字を得点',
                icon: Icons.colorize,
                onPressed: controller.freeBattle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: MetalActionButton(
                title: '撤退',
                subtitle: 'カードを手札に戻して温存\n残り ×${state.retreatsRemaining}',
                icon: Icons.smoke_free_outlined,
                danger: true,
                onPressed: state.retreatsRemaining > 0
                    ? controller.freeRetreat
                    : null,
              ),
            ),
          ],
        ),
      );
    }
    if (state.step == TutorialStep.chooseAmbush) {
      return Center(
        child: SizedBox(
          width: double.infinity,
          child: MetalActionButton(
            title: '奇襲する',
            subtitle: '逃げる相手と強制決戦\n残り ×${state.ambushesRemaining}',
            icon: Icons.flash_on,
            onPressed: controller.ambush,
          ),
        ),
      );
    }
    if (state.step == TutorialStep.result) {
      final hit =
          state.lesson == 7 &&
          state.learning?.startsWith('READ SUCCESS') == true;
      return OrnatePanel(
        highlighted: hit,
        padding: const EdgeInsets.all(9),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (hit)
              const Text(
                'READ SUCCESS　読み的中！',
                style: TextStyle(
                  color: AppColors.goldBright,
                  fontWeight: FontWeight.w700,
                ),
              ),
            if (state.learning != null)
              Text(
                state.learning!,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontSize: 10),
              ),
            if (state.result != null)
              Text(
                '${state.result!.playerCard.attribute.label} '
                '${state.result!.playerCard.number}  VS  '
                '${state.result!.cpuCard.attribute.label} '
                '${state.result!.cpuCard.number}'
                '${state.result!.outcome == BattleOutcome.playerWin ? '　+${state.result!.pointsAwarded} pt' : ''}',
                key: const Key('tutorial-result-detail'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.goldBright,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: MetalActionButton(
                title: state.lesson == 7 ? '続ける' : '次へ',
                compact: true,
                onPressed: controller.next,
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _TutorialCompleted extends StatelessWidget {
  const _TutorialCompleted({required this.onBeginner});

  final VoidCallback onBeginner;

  @override
  Widget build(BuildContext context) {
    return PortraitAppFrame(
      padding: EdgeInsets.zero,
      child: MaskdBackground(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Center(
            child: OrnatePanel(
              padding: const EdgeInsets.all(24),
              highlighted: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.workspace_premium,
                    size: 64,
                    color: AppColors.gold,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'TRAINING COMPLETE',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.gold,
                      letterSpacing: 2,
                    ),
                  ),
                  Text(
                    '訓練完了',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.ivory,
                      fontFamily: 'serif',
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    '相手の行動を読めれば、\n勝率は大きく変わります。',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: MetalActionButton(
                      title: '鉄壁仮面ゼファへ挑む',
                      subtitle: 'CPU 初級へ',
                      icon: Icons.shield_outlined,
                      onPressed: onBeginner,
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(
                      'ホームへ',
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _trialOrdinal(int lesson) {
  const values = ['第一', '第二', '第三', '第四', '第五', '第六', '第七'];
  return '${values[lesson - 1]}の試練';
}

String _trialTitle(int lesson) => switch (lesson) {
  1 => '仮面を選べ',
  2 => '相性を見抜け',
  3 => '数の力を測れ',
  4 => '退路を選べ',
  5 => '奇襲を放て',
  6 => '勝利の価値を知れ',
  _ => '仮面の意図を読め',
};

String _stepLabel(TutorialState state) => switch (state.step) {
  TutorialStep.chooseCard => 'STEP 1　仮面を1枚選ぶ',
  TutorialStep.chooseAction => 'STEP 2　相手の意思を読む',
  TutorialStep.chooseRetreat => 'STEP 2　不利な勝負から撤退する',
  TutorialStep.chooseAmbush => 'SPECIAL　撤退を奇襲で阻止する',
  TutorialStep.result => 'STEP 3　結果と理由を確認する',
  TutorialStep.completed => 'COMPLETE',
};
