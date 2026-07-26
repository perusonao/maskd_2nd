import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maskd_2nd/app/theme/app_colors.dart';
import 'package:maskd_2nd/features/game/game_screen.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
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

    if (state.step == TutorialStep.intro) {
      return _IntroScreen(
        page: state.introPage,
        onNext: controller.nextIntro,
        onClose: () => Navigator.of(context).pop(),
      );
    }
    if (state.step == TutorialStep.completed) {
      return _TutorialCompleted(
        onBeginner: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => const GameScreen(mode: GameMode.cpuBeginner),
          ),
        ),
        onHome: () => Navigator.of(context).pop(),
      );
    }

    return PortraitAppFrame(
      padding: EdgeInsets.zero,
      child: MaskdBackground(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 7, 12, 8),
          child: Column(
            children: [
              _TrainingHeader(
                lesson: state.lesson,
                onClose: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 5),
              Text(
                _trialOrdinal(state.lesson),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.gold,
                  letterSpacing: 2,
                  fontSize: 9,
                ),
              ),
              Text(
                _trialTitle(state.lesson),
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 4),
              _LearningGoal(objective: state.objective),
              const SizedBox(height: 5),
              _PromptPanel(state: state),
              const SizedBox(height: 6),
              Expanded(flex: 5, child: _TutorialDuel(state: state)),
              const SizedBox(height: 6),
              Expanded(
                flex: 3,
                child: _TutorialControls(state: state, controller: controller),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IntroScreen extends StatelessWidget {
  const _IntroScreen({
    required this.page,
    required this.onNext,
    required this.onClose,
  });

  final int page;
  final VoidCallback onNext;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return PortraitAppFrame(
      padding: EdgeInsets.zero,
      child: MaskdBackground(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    key: const Key('intro-close'),
                    tooltip: '閉じる',
                    onPressed: onClose,
                    icon: const Icon(
                      Icons.close,
                      color: AppColors.textMuted,
                      size: 19,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'INTRO  $page/4',
                      key: const Key('intro-progress'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.goldBright,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 2.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              Row(
                children: List.generate(
                  4,
                  (index) => Expanded(
                    child: Container(
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      color: index < page
                          ? AppColors.gold
                          : AppColors.goldDark.withValues(alpha: .35),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                _introTitle(page),
                style: Theme.of(
                  context,
                ).textTheme.headlineSmall?.copyWith(fontSize: 22),
              ),
              const SizedBox(height: 6),
              Text(
                _introLead(page),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.goldBright,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 10),
              Expanded(child: _IntroBody(page: page)),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: MetalActionButton(
                  key: const Key('intro-next'),
                  title: page == 4 ? '訓練を始める' : '次へ',
                  subtitle: page == 4 ? 'Lesson 1へ' : null,
                  icon: page == 4 ? Icons.flag_outlined : Icons.arrow_forward,
                  onPressed: onNext,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IntroBody extends StatelessWidget {
  const _IntroBody({required this.page});

  final int page;

  @override
  Widget build(BuildContext context) {
    return OrnatePanel(
      highlighted: page == 4,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: switch (page) {
        1 => const Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Text(
              'お互いに0〜5の6枚の仮面を持ち、\n毎回1枚を裏向きで場に出します。',
              textAlign: TextAlign.center,
            ),
            _FaceDownDuel(),
            Text('相手が何を出したのかを考えながら\n勝負してください。', textAlign: TextAlign.center),
          ],
        ),
        2 => Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const Text(
              'お互いが仮面を出したら、\n「決戦」か「撤退」を選びます。',
              textAlign: TextAlign.center,
            ),
            const _IntroAction(
              icon: Icons.colorize,
              title: '決戦',
              detail: 'カードを公開して勝負',
            ),
            const _IntroAction(
              icon: Icons.smoke_free_outlined,
              title: '撤退',
              detail: 'カードを手札へ戻す　1試合2回まで',
              danger: true,
            ),
            Text(
              '撤退は負けではありません。\n大切なカードを後の勝負へ残す戦略です。',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.goldBright,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        3 => Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const Text(
              '決戦に勝つと、\n負けた相手カードの数字が得点になります。',
              textAlign: TextAlign.center,
            ),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GameCardWidget(
                  card: GameCard(attribute: CardAttribute.sun, number: 4),
                  compact: true,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  child: Text(
                    'WIN\nVS',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.goldBright),
                  ),
                ),
                GameCardWidget(
                  card: GameCard(attribute: CardAttribute.moon, number: 5),
                  compact: true,
                ),
              ],
            ),
            const Text(
              '相手の「5」 → +5 pt',
              style: TextStyle(
                color: AppColors.goldBright,
                fontWeight: FontWeight.w900,
                fontSize: 17,
              ),
            ),
            const Text(
              '自分ではなく、相手の数字が得点。\n高い数字は強いぶん、倒されるリスクも大きい。',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        _ => Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const Icon(
              Icons.visibility_outlined,
              color: AppColors.gold,
              size: 38,
            ),
            const Text(
              '相手が撤退した。',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            const Wrap(
              alignment: WrapAlignment.center,
              spacing: 7,
              runSpacing: 7,
              children: [
                _ThoughtChip('強いカードを守った？'),
                _ThoughtChip('奇襲を警戒した？'),
                _ThoughtChip('次も撤退する？'),
              ],
            ),
            const Text('相手の行動から意図を読み、\n次の一手を考える。', textAlign: TextAlign.center),
            Text(
              'それがMASKDです。',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.goldBright,
                fontSize: 20,
              ),
            ),
          ],
        ),
      },
    );
  }
}

class _FaceDownDuel extends StatelessWidget {
  const _FaceDownDuel();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Text('相手', style: TextStyle(color: AppColors.gold)),
        GameCardWidget(card: null, faceDown: true, compact: true),
        Padding(
          padding: EdgeInsets.symmetric(vertical: 3),
          child: Text('VS', style: TextStyle(color: AppColors.goldBright)),
        ),
        GameCardWidget(card: null, faceDown: true, compact: true),
        Text('あなた', style: TextStyle(color: AppColors.gold)),
      ],
    );
  }
}

class _IntroAction extends StatelessWidget {
  const _IntroAction({
    required this.icon,
    required this.title,
    required this.detail,
    this.danger = false,
  });

  final IconData icon;
  final String title;
  final String detail;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: danger
            ? AppColors.danger.withValues(alpha: .16)
            : AppColors.surfaceRaised,
        border: Border.all(color: danger ? AppColors.danger : AppColors.gold),
      ),
      child: Row(
        children: [
          Icon(icon, color: danger ? AppColors.danger : AppColors.gold),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              detail,
              textAlign: TextAlign.end,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _ThoughtChip extends StatelessWidget {
  const _ThoughtChip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.goldDark),
        color: AppColors.surface,
      ),
      child: Text(text, style: const TextStyle(fontSize: 10)),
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
              height: 34,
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

class _LearningGoal extends StatelessWidget {
  const _LearningGoal({required this.objective});

  final String objective;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        border: Border.all(color: AppColors.goldDark),
      ),
      child: Column(
        children: [
          const Text(
            '今回覚えること',
            style: TextStyle(
              color: AppColors.gold,
              fontSize: 8,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          Text(
            objective,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _PromptPanel extends StatelessWidget {
  const _PromptPanel({required this.state});

  final TutorialState state;

  @override
  Widget build(BuildContext context) {
    return OrnatePanel(
      highlighted:
          state.step == TutorialStep.readQuizResult && state.quizCorrect,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
                letterSpacing: 1.3,
              ),
            ),
            Text(
              state.prompt,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _TutorialDuel extends StatelessWidget {
  const _TutorialDuel({required this.state});

  final TutorialState state;

  @override
  Widget build(BuildContext context) {
    final revealed =
        state.result != null ||
        state.step == TutorialStep.chooseAmbush ||
        state.step == TutorialStep.chooseRetreat ||
        (state.lesson >= 2 &&
            state.lesson <= 6 &&
            state.step == TutorialStep.chooseCard);
    return OrnatePanel(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(
            state.lesson == 7 ? '鉄壁仮面ゼファ' : '訓練官',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.gold,
              letterSpacing: 1.2,
            ),
          ),
          GameCardWidget(
            card: state.cpuCard,
            faceDown: !revealed,
            compact: true,
          ),
          const _VsMark(),
          GameCardWidget(
            card: state.selectedCard,
            faceDown:
                state.selectedCard != null &&
                state.result == null &&
                !state.cardReturned,
            compact: true,
          ),
          const Text(
            'あなた',
            style: TextStyle(color: AppColors.gold, fontSize: 9),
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
    return const Row(
      children: [
        Expanded(child: Divider(color: AppColors.goldDark)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            'VS',
            style: TextStyle(
              color: AppColors.goldBright,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Expanded(child: Divider(color: AppColors.goldDark)),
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
    if (state.step == TutorialStep.lessonBriefing) {
      return Center(
        child: SizedBox(
          width: double.infinity,
          child: MetalActionButton(
            key: const Key('lesson-begin'),
            title: state.lesson == 7 ? '推理を始める' : '理解して操作へ',
            subtitle: state.lesson == 7 ? 'ゼファの行動を振り返る' : '自分のペースで進む',
            icon: Icons.arrow_forward,
            onPressed: controller.beginLesson,
          ),
        ),
      );
    }
    if (state.step == TutorialStep.readQuiz) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _QuizButton(
            key: const Key('quiz-strong'),
            label: 'A　強いカードを守りたかった',
            onPressed: () =>
                controller.answerReadQuiz(ReadQuizChoice.protectStrongCard),
          ),
          const SizedBox(height: 7),
          _QuizButton(
            key: const Key('quiz-weak'),
            label: 'B　弱いカードを捨てたかった',
            onPressed: () =>
                controller.answerReadQuiz(ReadQuizChoice.discardWeakCard),
          ),
        ],
      );
    }
    if (state.step == TutorialStep.readQuizResult) {
      return OrnatePanel(
        highlighted: state.quizCorrect,
        padding: const EdgeInsets.all(9),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (state.quizCorrect)
              const Text(
                'READ SUCCESS　読み的中！',
                style: TextStyle(
                  color: AppColors.goldBright,
                  fontWeight: FontWeight.w800,
                ),
              ),
            Text(
              state.learning!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11),
            ),
            const SizedBox(height: 7),
            SizedBox(
              width: double.infinity,
              child: MetalActionButton(
                key: const Key('use-read'),
                title: '読みを次の一手へ',
                subtitle: '推理を使ってカードを選ぶ',
                compact: true,
                onPressed: controller.useRead,
              ),
            ),
          ],
        ),
      );
    }
    if (state.step == TutorialStep.chooseCard) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            '手札から1枚選ぶ',
            style: TextStyle(
              color: AppColors.gold,
              fontSize: 9,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: state.playerCards
                .map(
                  (card) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: GameCardWidget(
                      key: Key(
                        'tutorial-card-${card.attribute.name}-${card.number}',
                      ),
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
            key: const Key('tutorial-retreat'),
            title: '撤退',
            subtitle: 'カードを手札へ戻して温存\n残り ×${state.retreatsRemaining}',
            icon: Icons.smoke_free_outlined,
            danger: true,
            onPressed: controller.retreat,
          ),
        ),
      );
    }
    if (state.step == TutorialStep.chooseAmbush) {
      return Center(
        child: SizedBox(
          width: double.infinity,
          child: MetalActionButton(
            key: const Key('tutorial-ambush'),
            title: '奇襲する',
            subtitle: '逃げる相手を強制的に決戦へ戻す\n残り ×${state.ambushesRemaining}',
            icon: Icons.flash_on,
            onPressed: controller.ambush,
          ),
        ),
      );
    }
    if (state.step == TutorialStep.chooseAction) {
      return Row(
        children: [
          Expanded(
            child: MetalActionButton(
              key: const Key('tutorial-battle'),
              title: '決戦',
              subtitle: '読みを信じてカードを公開',
              icon: Icons.colorize,
              onPressed: controller.battle,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: MetalActionButton(
              key: const Key('tutorial-read-retreat'),
              title: '撤退',
              subtitle: 'カードを温存\n残り ×${state.retreatsRemaining}',
              icon: Icons.smoke_free_outlined,
              danger: true,
              onPressed: state.retreatsRemaining > 0
                  ? controller.retreatFromRead
                  : null,
            ),
          ),
        ],
      );
    }
    if (state.step == TutorialStep.result) {
      final readSuccess =
          state.lesson == 7 && state.result?.outcome == BattleOutcome.playerWin;
      return OrnatePanel(
        highlighted: readSuccess,
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (readSuccess)
              const Text(
                'READ SUCCESS　読み的中！',
                style: TextStyle(
                  color: AppColors.goldBright,
                  fontWeight: FontWeight.w800,
                ),
              ),
            if (state.learning != null)
              Text(
                state.learning!,
                textAlign: TextAlign.center,
                maxLines: 3,
                style: const TextStyle(fontSize: 10),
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
                key: const Key('lesson-next'),
                title: state.lesson == 7 ? '訓練を完了する' : '次へ',
                subtitle: '結果と理由を確認して進む',
                compact: true,
                onPressed: controller.nextLesson,
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _QuizButton extends StatelessWidget {
  const _QuizButton({required this.label, required this.onPressed, super.key});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ivory,
          side: const BorderSide(color: AppColors.gold),
          padding: const EdgeInsets.symmetric(vertical: 11),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }
}

class _TutorialCompleted extends StatelessWidget {
  const _TutorialCompleted({required this.onBeginner, required this.onHome});

  final VoidCallback onBeginner;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    return PortraitAppFrame(
      padding: EdgeInsets.zero,
      child: MaskdBackground(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Center(
            child: OrnatePanel(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
              highlighted: true,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.workspace_premium,
                    size: 42,
                    color: AppColors.gold,
                  ),
                  const Text(
                    'TRAINING COMPLETE',
                    style: TextStyle(
                      color: AppColors.gold,
                      fontSize: 10,
                      letterSpacing: 2,
                    ),
                  ),
                  Text(
                    '訓練完了',
                    style: Theme.of(
                      context,
                    ).textTheme.headlineMedium?.copyWith(fontSize: 24),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'MASKDの戦い方',
                    style: TextStyle(
                      color: AppColors.goldBright,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const _SummaryLine('①', '仮面を裏向きで出す'),
                  const _SummaryLine('②', '相手を読んで「決戦 / 撤退」'),
                  const _SummaryLine('③', '勝てば「相手の数字」が得点'),
                  const _SummaryLine('④', '行動から次の一手を読む'),
                  const SizedBox(height: 10),
                  const Text(
                    '相手の仮面ではなく、\n相手の思考を読め。',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.goldBright,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: MetalActionButton(
                      key: const Key('completed-beginner'),
                      title: 'CPU初級へ',
                      subtitle: '鉄壁仮面ゼファへ挑む',
                      icon: Icons.shield_outlined,
                      onPressed: onBeginner,
                    ),
                  ),
                  TextButton(
                    key: const Key('completed-home'),
                    onPressed: onHome,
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

class _SummaryLine extends StatelessWidget {
  const _SummaryLine(this.number, this.text);

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(
            number,
            style: const TextStyle(
              color: AppColors.gold,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 11))),
        ],
      ),
    );
  }
}

String _introTitle(int page) => switch (page) {
  1 => 'MASKDとは？',
  2 => '勝負する？ 退く？',
  3 => '相手の数字を奪え',
  _ => '仮面の意図を読め',
};

String _introLead(int page) => switch (page) {
  1 => '相手の行動を読む心理戦ゲーム',
  2 => '決戦と撤退を選ぶ',
  3 => '相手の数字が得点',
  _ => 'カードより、相手の思考を見る',
};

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
  TutorialStep.lessonBriefing => 'LESSON GUIDE　説明を読んでから進む',
  TutorialStep.chooseCard => 'STEP 1　仮面を1枚選ぶ',
  TutorialStep.chooseAction => 'STEP 2　読みを行動に変える',
  TutorialStep.chooseRetreat => 'STEP 2　カードを温存する',
  TutorialStep.chooseAmbush => 'SPECIAL　撤退を奇襲で阻止する',
  TutorialStep.readQuiz => 'READ　相手の意図を推理する',
  TutorialStep.readQuizResult => 'ANSWER　推理の理由を確認する',
  TutorialStep.result => 'RESULT　結果と理由を確認する',
  TutorialStep.completed => 'COMPLETE',
  TutorialStep.intro => 'INTRO',
};
