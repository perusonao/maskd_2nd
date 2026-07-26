import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maskd_2nd/core/analytics/analytics_event.dart';
import 'package:maskd_2nd/core/analytics/analytics_service.dart';
import 'package:maskd_2nd/features/game/logic/battle_rules.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/tutorial/tutorial_state.dart';

final tutorialControllerProvider =
    NotifierProvider.autoDispose<TutorialController, TutorialState>(
      TutorialController.new,
    );

class TutorialController extends Notifier<TutorialState> {
  late AnalyticsService _analytics;

  @override
  TutorialState build() {
    _analytics = ref.read(analyticsServiceProvider);
    _analytics.log(AnalyticsEvent.tutorialStarted);
    return TutorialState.intro();
  }

  void nextIntro() {
    if (state.step != TutorialStep.intro) return;
    if (state.introPage < 4) {
      state = state.copyWith(introPage: state.introPage + 1);
      return;
    }
    _startLesson(1);
  }

  void beginLesson() {
    if (state.step != TutorialStep.lessonBriefing) return;
    if (state.lesson == 2) {
      state = state.copyWith(step: TutorialStep.attributeGuide);
      return;
    }
    if (state.lesson == 7) {
      state = state.copyWith(step: TutorialStep.readEvidence);
      return;
    }
    state = state.copyWith(step: TutorialStep.chooseCard);
  }

  void acknowledgeAttributeGuide() {
    if (state.step != TutorialStep.attributeGuide) return;
    state = state.copyWith(
      step: TutorialStep.chooseCard,
      prompt: '相手はMOON。MOONに強い仮面を選んでください。',
    );
  }

  void acknowledgeEvidence() {
    if (state.step != TutorialStep.readEvidence) return;
    state = state.copyWith(
      step: TutorialStep.readQuiz,
      prompt: 'ゼファはなぜ撤退したと思う？',
    );
  }

  void answerReadQuiz(ReadQuizChoice choice) {
    if (state.step != TutorialStep.readQuiz) return;
    state = state.copyWith(
      step: TutorialStep.readQuizResult,
      quizChoice: choice,
      prompt: choice == ReadQuizChoice.protectStrongCard
          ? 'READ SUCCESS　読み的中！'
          : '別の可能性も考えてみよう',
    );
  }

  void useRead() {
    if (state.step != TutorialStep.readQuizResult) return;
    state = state.copyWith(
      step: TutorialStep.chooseCard,
      prompt: 'この読みを使って、次の一手を考えよう。',
    );
  }

  void selectCard(GameCard card) {
    if (state.step != TutorialStep.chooseCard) return;
    if (state.lesson == 2 && card.attribute != CardAttribute.sun) {
      state = state.copyWith(prompt: '矢印の先に強い。相性をもう一度確認しよう。');
      return;
    }
    if (state.lesson == 3 && card.number != 5) {
      state = state.copyWith(prompt: '同じ属性です。数字を比べて選ぼう。');
      return;
    }
    if (state.lesson == 1) {
      state = state.copyWith(
        selectedCard: card,
        step: TutorialStep.result,
        page: 0,
      );
      return;
    }
    if (state.lesson == 4) {
      state = state.copyWith(
        selectedCard: card,
        step: TutorialStep.chooseRetreat,
        prompt: '大切なカードを失いたくない時は、撤退できます。',
      );
      return;
    }
    if (state.lesson == 5) {
      state = state.copyWith(
        selectedCard: card,
        step: TutorialStep.ambushStory,
        page: 0,
        prompt: 'ゼファが撤退した。',
      );
      return;
    }
    if (state.lesson == 7) {
      state = state.copyWith(
        selectedCard: card,
        step: TutorialStep.chooseAction,
        prompt: '読みを行動に変えよう。決戦か撤退を選んでください。',
      );
      return;
    }
    _resolve(card);
  }

  void advanceAmbushStory() {
    if (state.step != TutorialStep.ambushStory) return;
    if (state.page < 2) {
      state = state.copyWith(page: state.page + 1);
      return;
    }
    state = state.copyWith(
      step: TutorialStep.chooseAmbush,
      page: 0,
      prompt: '逃がしたくないなら、奇襲できます。',
    );
  }

  void battle() {
    if (state.lesson != 7 ||
        state.step != TutorialStep.chooseAction ||
        state.selectedCard == null) {
      return;
    }
    _resolve(state.selectedCard!);
  }

  void retreatFromRead() {
    if (state.lesson != 7 ||
        state.step != TutorialStep.chooseAction ||
        state.retreatsRemaining == 0) {
      return;
    }
    _analytics.log(AnalyticsEvent.retreatUsed, {'mode': 'tutorial_read'});
    state = state.copyWith(
      step: TutorialStep.result,
      page: 0,
      retreatsRemaining: state.retreatsRemaining - 1,
      cardReturned: true,
    );
  }

  void retreat() {
    if (state.step != TutorialStep.chooseRetreat) return;
    _analytics.log(AnalyticsEvent.retreatUsed, {'mode': 'tutorial'});
    state = state.copyWith(
      step: TutorialStep.result,
      page: 0,
      retreatsRemaining: state.retreatsRemaining - 1,
      cardReturned: true,
    );
  }

  void ambush() {
    if (state.step != TutorialStep.chooseAmbush || state.selectedCard == null) {
      return;
    }
    _analytics.log(AnalyticsEvent.ambushUsed, {'mode': 'tutorial'});
    final result = BattleRules.resolve(
      playerCard: state.selectedCard!,
      cpuCard: state.cpuCard!,
    );
    final points = result.outcome == BattleOutcome.playerWin
        ? result.pointsAwarded
        : 0;
    state = state.copyWith(
      step: TutorialStep.result,
      page: 0,
      result: result,
      score: state.score + points,
      ambushesRemaining: state.ambushesRemaining - 1,
    );
  }

  void advanceResult() {
    if (state.step != TutorialStep.result) return;
    if (state.page + 1 < resultPageCount(state.lesson)) {
      state = state.copyWith(page: state.page + 1);
      return;
    }
    _analytics.log(AnalyticsEvent.tutorialLessonCompleted, {
      'lesson': state.lesson,
    });
    if (state.lesson == 7) {
      _analytics.log(AnalyticsEvent.tutorialCompleted);
      state = state.copyWith(step: TutorialStep.completed);
      return;
    }
    _startLesson(state.lesson + 1);
  }

  void _resolve(GameCard card) {
    final result = BattleRules.resolve(
      playerCard: card,
      cpuCard: state.cpuCard!,
    );
    final points = result.outcome == BattleOutcome.playerWin
        ? result.pointsAwarded
        : 0;
    state = state.copyWith(
      selectedCard: card,
      step: TutorialStep.result,
      page: 0,
      result: result,
      score: state.score + points,
    );
  }

  void _startLesson(int lesson) {
    _analytics.log(AnalyticsEvent.tutorialLessonStarted, {'lesson': lesson});
    final data = switch (lesson) {
      1 => (
        '仮面を選べ',
        'カードを場へ出す操作を覚える',
        'まずは手札から仮面を1枚選んでください。',
        const [GameCard(attribute: CardAttribute.sun, number: 4)],
        const GameCard(attribute: CardAttribute.sun, number: 1),
      ),
      2 => (
        '相性を見抜け',
        '基本3属性の相性を覚える',
        '基本3属性は三すくみ。まず全体像を確認します。',
        const [
          GameCard(attribute: CardAttribute.sun, number: 1),
          GameCard(attribute: CardAttribute.moon, number: 4),
          GameCard(attribute: CardAttribute.dark, number: 3),
        ],
        const GameCard(attribute: CardAttribute.moon, number: 5),
      ),
      3 => (
        '数の力を測れ',
        '同じ属性なら数字を比べる',
        '同じ属性同士では、数字を比べます。',
        const [
          GameCard(attribute: CardAttribute.sun, number: 5),
          GameCard(attribute: CardAttribute.sun, number: 1),
        ],
        const GameCard(attribute: CardAttribute.sun, number: 2),
      ),
      4 => (
        '退路を選べ',
        '撤退でカードを温存する',
        'この勝負は不利です。',
        const [GameCard(attribute: CardAttribute.moon, number: 1)],
        const GameCard(attribute: CardAttribute.sun, number: 4),
      ),
      5 => (
        '奇襲を放て',
        '撤退を阻止する意味を覚える',
        'ゼファが大切なカードを守る場面を見てみよう。',
        const [GameCard(attribute: CardAttribute.moon, number: 4)],
        const GameCard(attribute: CardAttribute.dark, number: 5),
      ),
      6 => (
        '勝利の価値を知れ',
        '得点と高い数字のリスクを知る',
        '相手の数字5に勝つと何が起きるか確認しよう。',
        const [GameCard(attribute: CardAttribute.sun, number: 1)],
        const GameCard(attribute: CardAttribute.moon, number: 5),
      ),
      _ => (
        '仮面の意図を読め',
        '公開情報から相手の意図を推理する',
        'まず、通常対戦でも見られる情報を観察しよう。',
        const [
          GameCard(attribute: CardAttribute.dark, number: 2),
          GameCard(attribute: CardAttribute.sun, number: 4),
        ],
        const GameCard(attribute: CardAttribute.sun, number: 3),
      ),
    };
    state = TutorialState(
      lesson: lesson,
      step: TutorialStep.lessonBriefing,
      title: data.$1,
      objective: data.$2,
      prompt: data.$3,
      playerCards: data.$4,
      cpuCard: data.$5,
      score: state.score,
      retreatsRemaining: state.retreatsRemaining,
      ambushesRemaining: state.ambushesRemaining,
    );
  }
}

int resultPageCount(int lesson) => switch (lesson) {
  1 => 2,
  2 => 2,
  3 => 2,
  4 => 4,
  5 => 3,
  6 => 6,
  7 => 2,
  _ => 1,
};
