import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maskd_2nd/app/theme/app_colors.dart';
import 'package:maskd_2nd/features/game/game_screen.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/game/widgets/attribute_help.dart';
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

    void skipToMatch() => Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const GameScreen(mode: GameMode.cpuBeginner),
      ),
    );

    if (state.step == TutorialStep.intro) {
      return _IntroScreen(
        onSkip: skipToMatch,
        page: state.introPage,
        onNext: controller.nextIntro,
        onClose: () => Navigator.of(context).pop(),
      );
    }
    if (state.step == TutorialStep.completed) {
      return _TutorialCompleted(
        onBeginner: skipToMatch,
        onHome: () => Navigator.of(context).pop(),
      );
    }

    return PortraitAppFrame(
      padding: EdgeInsets.zero,
      child: MaskdBackground(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 7, 12, 9),
          child: Column(
            children: [
              _TrainingHeader(
                lesson: state.lesson,
                onSkip: skipToMatch,
                onClose: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 4),
              Text(
                _trialOrdinal(state.lesson),
                style: const TextStyle(
                  color: AppColors.gold,
                  fontSize: 8,
                  letterSpacing: 2,
                ),
              ),
              Text(
                state.title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 7),
              Expanded(
                child: _LessonBody(state: state, controller: controller),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LessonBody extends StatelessWidget {
  const _LessonBody({required this.state, required this.controller});

  final TutorialState state;
  final TutorialController controller;

  @override
  Widget build(BuildContext context) {
    if (state.step == TutorialStep.lessonBriefing) {
      return _SingleMessage(
        eyebrow: '今回覚えること',
        message: state.objective,
        supplement: state.prompt,
        buttonKey: const Key('lesson-begin'),
        buttonLabel: state.lesson == 7 ? '観察を始める' : 'はじめる',
        onPressed: controller.beginLesson,
      );
    }
    if (state.step == TutorialStep.attributeGuide) {
      return _AttributeGuide(
        onAck: controller.acknowledgeAttributeGuide,
        onDetails: () => showAttributeHelp(context),
      );
    }
    if (state.step == TutorialStep.readEvidence) {
      return _ReadEvidence(onNext: controller.acknowledgeEvidence);
    }

    return Column(
      children: [
        _MessageStrip(state: state),
        const SizedBox(height: 7),
        Expanded(child: _TutorialDuel(state: state)),
        const SizedBox(height: 7),
        _TutorialControls(state: state, controller: controller),
      ],
    );
  }
}

class _MessageStrip extends StatelessWidget {
  const _MessageStrip({required this.state});

  final TutorialState state;

  @override
  Widget build(BuildContext context) {
    final message = switch (state.step) {
      TutorialStep.ambushStory => switch (state.page) {
        0 => 'ゼファが撤退した。',
        1 => '強いカードを守ろうとしているのかもしれない。',
        _ => '逃がしたくないなら、奇襲できます。',
      },
      TutorialStep.readQuizResult when state.quizCorrect =>
        '高い数字を温存しようとしている可能性があります。',
      TutorialStep.readQuizResult => '公開情報から、別の可能性も考えてみよう。',
      TutorialStep.result => _resultMessage(state),
      _ => state.prompt,
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: OrnatePanel(
        key: ValueKey('${state.step}-${state.page}-$message'),
        highlighted:
            state.step == TutorialStep.readQuizResult && state.quizCorrect,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        child: SizedBox(
          width: double.infinity,
          child: Text(
            message,
            key: const Key('tutorial-message'),
            textAlign: TextAlign.center,
            maxLines: 3,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ),
      ),
    );
  }
}

class _AttributeGuide extends StatelessWidget {
  const _AttributeGuide({required this.onAck, required this.onDetails});

  final VoidCallback onAck;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: OrnatePanel(
            highlighted: true,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(
                  '基本の3属性',
                  style: TextStyle(
                    color: AppColors.goldBright,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                AttributeCycleDiagram(),
                Text('矢印の先に強い', style: TextStyle(color: AppColors.gold)),
                Divider(color: AppColors.goldDark),
                Text(
                  'SUN / MOON / DARK ＝ 基本属性\nAIR / KAOS ＝ 特殊属性',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('attribute-guide-details'),
                onPressed: onDetails,
                icon: const Icon(Icons.help_outline, size: 17),
                label: const Text('特殊属性を見る'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: MetalActionButton(
                key: const Key('attribute-guide-ack'),
                title: 'わかった',
                compact: true,
                onPressed: onAck,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReadEvidence extends StatelessWidget {
  const _ReadEvidence({required this.onNext});

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: OrnatePanel(
            highlighted: true,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                const Text(
                  '推理材料',
                  style: TextStyle(
                    color: AppColors.goldBright,
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                ),
                const Text(
                  'この模擬戦で公開された記録',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 10),
                ),
                _EvidenceRow(
                  icon: Icons.history,
                  label: '前の勝負',
                  value: 'ゼファ → 撤退',
                ),
                const _EvidenceCards(label: '使用済み', values: ['0', '2', '3']),
                const _EvidenceCards(label: '残り候補', values: ['1', '4', '5']),
                _EvidenceRow(
                  icon: Icons.smoke_free_outlined,
                  label: '撤退',
                  value: '残り ×1',
                ),
                const Text(
                  '見えている情報だけで、相手の意図を考える。',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.gold, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: MetalActionButton(
            key: const Key('evidence-next'),
            title: '推理する',
            compact: true,
            onPressed: onNext,
          ),
        ),
      ],
    );
  }
}

class _EvidenceRow extends StatelessWidget {
  const _EvidenceRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.gold),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 11))),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
        ),
      ],
    );
  }
}

class _EvidenceCards extends StatelessWidget {
  const _EvidenceCards({required this.label, required this.values});

  final String label;
  final List<String> values;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 11))),
        for (final value in values)
          Container(
            margin: const EdgeInsets.only(left: 5),
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surfaceRaised,
              border: Border.all(color: AppColors.goldDark),
            ),
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.goldBright,
                fontWeight: FontWeight.w900,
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
        state.result != null ||
        state.step == TutorialStep.chooseAmbush ||
        state.step == TutorialStep.chooseRetreat ||
        state.step == TutorialStep.ambushStory ||
        (state.lesson >= 2 &&
            state.lesson <= 6 &&
            state.step == TutorialStep.chooseCard);
    return OrnatePanel(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(
            state.lesson >= 5 ? '鉄壁仮面ゼファ' : '訓練官',
            style: const TextStyle(
              color: AppColors.gold,
              fontSize: 9,
              letterSpacing: 1.2,
            ),
          ),
          GameCardWidget(
            card: state.cpuCard,
            faceDown: !revealed,
            // 本戦と同じく、自分も出した後は相手の数字だけが見える。
            showNumber: state.selectedCard != null,
            compact: true,
          ),
          const Row(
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
          ),
          GameCardWidget(card: state.selectedCard, compact: true),
          const Text(
            'あなた',
            style: TextStyle(color: AppColors.gold, fontSize: 9),
          ),
        ],
      ),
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
        mainAxisSize: MainAxisSize.min,
        children: [
          if (state.lesson == 2)
            TextButton.icon(
              key: const Key('tutorial-attribute-help'),
              onPressed: () => showAttributeHelp(context),
              icon: const Icon(Icons.hub_outlined, size: 15),
              label: const Text('相性を見る'),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final card in state.playerCards)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5),
                  child: GameCardWidget(
                    key: Key(
                      'tutorial-card-${card.attribute.name}-${card.number}',
                    ),
                    card: card,
                    compact: true,
                    onTap: () => controller.selectCard(card),
                  ),
                ),
            ],
          ),
        ],
      );
    }
    if (state.step == TutorialStep.chooseRetreat) {
      return MetalActionButton(
        key: const Key('tutorial-retreat'),
        title: '撤退',
        subtitle: 'カードを手札に戻す　残り ×${state.retreatsRemaining}',
        icon: Icons.smoke_free_outlined,
        danger: true,
        onPressed: controller.retreat,
      );
    }
    if (state.step == TutorialStep.ambushStory) {
      return MetalActionButton(
        key: const Key('ambush-story-next'),
        title: state.page == 2 ? '選択へ' : '次へ',
        compact: true,
        onPressed: controller.advanceAmbushStory,
      );
    }
    if (state.step == TutorialStep.chooseAmbush) {
      return Row(
        children: [
          Expanded(
            child: MetalActionButton(
              key: const Key('tutorial-ambush'),
              title: '奇襲する',
              subtitle: '撤退を無効にして強制決戦\n残り ×${state.ambushesRemaining}',
              icon: Icons.flash_on,
              onPressed: controller.ambush,
            ),
          ),
          const SizedBox(width: 7),
          const Expanded(
            child: MetalActionButton(
              key: Key('tutorial-decline-ambush'),
              title: '見逃す',
              subtitle: '相手はカードを選び直す\nこの訓練では使用しません',
              danger: true,
              onPressed: null,
            ),
          ),
        ],
      );
    }
    if (state.step == TutorialStep.readQuiz) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _QuizButton(
            key: const Key('quiz-protect'),
            label: 'A　強いカードを守ろうとした',
            onPressed: () =>
                controller.answerReadQuiz(ReadQuizChoice.protectStrongCard),
          ),
          const SizedBox(height: 7),
          _QuizButton(
            key: const Key('quiz-discard'),
            label: 'B　弱いカードを早く使いたかった',
            onPressed: () =>
                controller.answerReadQuiz(ReadQuizChoice.discardWeakCard),
          ),
        ],
      );
    }
    if (state.step == TutorialStep.readQuizResult) {
      return MetalActionButton(
        key: const Key('quiz-use-read'),
        title: 'この読みを次の一手へ',
        subtitle: '可能性をもとにカードを選ぶ',
        onPressed: controller.useRead,
      );
    }
    if (state.step == TutorialStep.chooseAction) {
      return Row(
        children: [
          Expanded(
            child: MetalActionButton(
              key: const Key('tutorial-read-battle'),
              title: '決戦',
              subtitle: '読みを信じて公開する',
              icon: Icons.colorize,
              onPressed: controller.battle,
            ),
          ),
          const SizedBox(width: 7),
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
      final last = state.page + 1 == resultPageCount(state.lesson);
      return MetalActionButton(
        key: const Key('lesson-next'),
        title: last
            ? state.lesson == 7
                  ? '訓練を完了する'
                  : '次のLessonへ'
            : '次へ',
        subtitle: '${state.page + 1} / ${resultPageCount(state.lesson)}',
        compact: true,
        onPressed: controller.advanceResult,
      );
    }
    return const SizedBox.shrink();
  }
}

class _SingleMessage extends StatelessWidget {
  const _SingleMessage({
    required this.eyebrow,
    required this.message,
    required this.supplement,
    required this.buttonKey,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String eyebrow;
  final String message;
  final String supplement;
  final Key buttonKey;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Center(
            child: OrnatePanel(
              highlighted: true,
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    eyebrow,
                    style: const TextStyle(
                      color: AppColors.gold,
                      fontSize: 9,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.goldBright,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    supplement,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: MetalActionButton(
            key: buttonKey,
            title: buttonLabel,
            onPressed: onPressed,
          ),
        ),
      ],
    );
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

class _SkipButton extends StatelessWidget {
  const _SkipButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 44,
      child: TextButton(
        key: const Key('tutorial-skip'),
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.goldBright,
          padding: EdgeInsets.zero,
        ),
        child: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            'スキップ\n対戦へ',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              height: 1.3,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _TrainingHeader extends StatelessWidget {
  const _TrainingHeader({
    required this.lesson,
    required this.onClose,
    required this.onSkip,
  });

  final VoidCallback onSkip;

  final int lesson;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            SizedBox(
              width: 72,
              height: 32,
              child: Align(
                alignment: Alignment.centerLeft,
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
            ),
            Expanded(
              child: Text(
                'TRAINING $lesson/7',
                textAlign: TextAlign.center,
                maxLines: 1,
                style: const TextStyle(
                  color: AppColors.goldBright,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.5,
                ),
              ),
            ),
            _SkipButton(onPressed: onSkip),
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

class _IntroScreen extends StatelessWidget {
  const _IntroScreen({
    required this.page,
    required this.onNext,
    required this.onClose,
    required this.onSkip,
  });

  final VoidCallback onSkip;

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
                  SizedBox(
                    width: 72,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        key: const Key('intro-close'),
                        onPressed: onClose,
                        icon: const Icon(
                          Icons.close,
                          color: AppColors.textMuted,
                          size: 19,
                        ),
                      ),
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
                  _SkipButton(onPressed: onSkip),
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

/// 高さが足りない端末では内容を縮小し、スクロールなしで収める。
class _FitHeight extends StatelessWidget {
  const _FitHeight({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: constraints.maxWidth,
            maxWidth: constraints.maxWidth,
            minHeight: constraints.maxHeight,
          ),
          child: IntrinsicHeight(child: child),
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
      child: _FitHeight(
        child: switch (page) {
          1 => const Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text(
                'お互いに0〜5の6枚の仮面を持ち、\n毎回1枚を裏向きで場に出します。',
                textAlign: TextAlign.center,
              ),
              _FaceDownDuel(),
              Text(
                '出した後は相手の数字だけが見えます。\n隠れた属性を読んで勝負します。',
                textAlign: TextAlign.center,
              ),
            ],
          ),
          2 => const Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text('仮面を出したら、\n「決戦」か「撤退」を選びます。', textAlign: TextAlign.center),
              _IntroAction(
                icon: Icons.colorize,
                title: '決戦',
                detail: 'カードを公開して勝負',
              ),
              _IntroAction(
                icon: Icons.smoke_free_outlined,
                title: '撤退',
                detail: '手札へ戻す　1試合2回',
                danger: true,
              ),
              Text('撤退は、大切なカードを\n後の勝負へ残す戦略です。', textAlign: TextAlign.center),
            ],
          ),
          3 => const Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text('決戦に勝つと、\n相手カードの数字が得点になります。', textAlign: TextAlign.center),
              Row(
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
              Text(
                '相手の「5」 → +5 pt',
                style: TextStyle(
                  color: AppColors.goldBright,
                  fontWeight: FontWeight.w900,
                  fontSize: 17,
                ),
              ),
              Text('高い数字は強いぶん、\n倒されるリスクも大きい。', textAlign: TextAlign.center),
            ],
          ),
          _ => const Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Icon(Icons.visibility_outlined, color: AppColors.gold, size: 38),
              Text(
                '相手が撤退した。',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
              ),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 7,
                runSpacing: 7,
                children: [
                  _ThoughtChip('強いカードを守った？'),
                  _ThoughtChip('奇襲を警戒した？'),
                  _ThoughtChip('次も撤退する？'),
                ],
              ),
              Text('相手の行動から意図を読み、\n次の一手を考える。', textAlign: TextAlign.center),
              Text(
                'それがMASKDです。',
                style: TextStyle(
                  color: AppColors.goldBright,
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
            ],
          ),
        },
      ),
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
                  const Text(
                    '訓練完了',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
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
                  const _SummaryLine('②', '公開情報から相手を読む'),
                  const _SummaryLine('③', '決戦 / 撤退を選ぶ'),
                  const _SummaryLine('④', '結果を次の読みへつなげる'),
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
                      subtitle: '同じ推理材料を見てゼファへ挑む',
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

String _resultMessage(TutorialState state) => switch (state.lesson) {
  1 => state.page == 0 ? '仮面を場に出せました。' : '毎回1枚を選びます。\n出した後は、相手の数字だけが見えます。',
  2 => state.page == 0 ? 'SUNの勝利！' : 'SUNはMOONに強い。',
  3 => state.page == 0 ? 'あなたの勝利！' : '5 > 2\n同じ属性なら数字が大きい方が勝ちます。',
  4 => switch (state.page) {
    0 => '撤退成功',
    1 => 'このカードを次の勝負に残せました。',
    2 => '撤退　×2 → ×1',
    _ => '撤退は逃げではなく、カードを温存する戦略です。',
  },
  5 => switch (state.page) {
    0 => '奇襲成功',
    1 => 'ゼファの撤退を阻止し、強制決戦しました。',
    _ => '奇襲は1試合に1回だけ。',
  },
  6 => switch (state.page) {
    0 => 'あなたの勝利！',
    1 => '相手の「5」 → +5 pt',
    2 => '勝つと、相手カードの数字が得点になります。',
    3 => '高い数字は強い。',
    4 => 'しかし――',
    _ => '強いカードをいつ出すかも重要です。\n最終ラウンドの決戦は得点2倍。',
  },
  7 =>
    state.page == 0
        ? 'READ SUCCESS　ゼファの守りを見抜いた！'
        : '観察 → 推理 → 行動 → 結果。\n本戦では使用済みから属性を絞る「看破」も。',
  _ => '',
};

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
