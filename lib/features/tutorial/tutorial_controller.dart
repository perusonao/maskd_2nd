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
    if (state.lesson == 7) {
      state = state.copyWith(
        step: TutorialStep.readQuiz,
        prompt: '前の勝負で、ゼファは撤退しました。なぜだと思いますか？',
      );
      return;
    }
    state = state.copyWith(step: TutorialStep.chooseCard);
  }

  void answerReadQuiz(ReadQuizChoice choice) {
    if (state.step != TutorialStep.readQuiz) return;
    state = state.copyWith(
      step: TutorialStep.readQuizResult,
      quizChoice: choice,
      prompt: choice == ReadQuizChoice.protectStrongCard
          ? 'READ SUCCESS　読み的中！'
          : 'その可能性もある。今回は別の意図でした',
      learning: 'ゼファは強いカードを温存しようとしていました。',
    );
  }

  void useRead() {
    if (state.step != TutorialStep.readQuizResult) return;
    state = state.copyWith(
      step: TutorialStep.chooseCard,
      prompt: 'その読みを使って、次の一手を考えてください',
    );
  }

  void selectCard(GameCard card) {
    if (state.step != TutorialStep.chooseCard) return;
    if (state.lesson == 1) {
      state = state.copyWith(
        selectedCard: card,
        step: TutorialStep.result,
        prompt: 'これで仮面を場に出せました。',
        learning: '毎回、手札から仮面を1枚選び、裏向きで場に出します。',
      );
      return;
    }
    if (state.lesson == 4) {
      state = state.copyWith(
        selectedCard: card,
        step: TutorialStep.chooseRetreat,
        prompt: '今回は勝つのが難しそうです。こんな時は撤退できます。',
      );
      return;
    }
    if (state.lesson == 5) {
      state = state.copyWith(
        selectedCard: card,
        step: TutorialStep.chooseAmbush,
        prompt: 'ゼファが撤退した。強いカードを守ろうとしているのかも。',
      );
      return;
    }
    if (state.lesson == 7) {
      state = state.copyWith(
        selectedCard: card,
        step: TutorialStep.chooseAction,
        prompt: '過去の撤退を手がかりに、決戦か撤退を選んでください。',
      );
      return;
    }
    _resolve(card);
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
      prompt: '撤退してカードを温存しました。',
      learning: '相手の行動を読んだうえで、勝負しないことも一つの答えです。',
      retreatsRemaining: state.retreatsRemaining - 1,
      cardReturned: true,
    );
  }

  void retreat() {
    if (state.step != TutorialStep.chooseRetreat) return;
    _analytics.log(AnalyticsEvent.retreatUsed, {'mode': 'tutorial'});
    state = state.copyWith(
      step: TutorialStep.result,
      prompt: '撤退 ×2 → 撤退 ×1',
      learning: 'カードを手札へ戻し、大切なカードを後の勝負に残せます。',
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
      result: result,
      score: state.score + points,
      prompt: '奇襲成功！ 逃げるゼファを強制決戦へ戻しました。',
      learning: '奇襲は撤退を阻止できます。ただし1試合に1回だけです。',
      ambushesRemaining: state.ambushesRemaining - 1,
    );
  }

  void nextLesson() {
    if (state.step != TutorialStep.result) return;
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
    final prompt = switch (state.lesson) {
      2 => 'SUNの勝利！',
      3 => 'あなたの勝利！　5 > 2',
      6 => '相手の5に勝利 → +5 pt',
      7 when result.outcome == BattleOutcome.playerWin =>
        'READ SUCCESS　ゼファの守りを見抜いた！',
      _ =>
        result.outcome == BattleOutcome.playerWin
            ? 'あなたの勝ち！'
            : result.outcome == BattleOutcome.cpuWin
            ? 'ゼファの勝ち'
            : '引き分け',
    };
    state = state.copyWith(
      selectedCard: card,
      step: TutorialStep.result,
      result: result,
      score: state.score + points,
      prompt: prompt,
      learning: _learningFor(state.lesson),
    );
  }

  String? _learningFor(int lesson) => switch (lesson) {
    2 => 'SUNはMOONに強い。',
    3 => '同じ属性なら、数字が大きい方が勝ちます。',
    6 => '相手の数字が得点。高い数字は強いぶん、倒されるリスクも大きい。',
    7 => '過去の行動 → 意図を推理 → 次のカードを選ぶ。それがMASKDです。',
    _ => null,
  };

  void _startLesson(int lesson) {
    _analytics.log(AnalyticsEvent.tutorialLessonStarted, {'lesson': lesson});
    final data = switch (lesson) {
      1 => (
        'Lesson 1　カードを出す',
        'カードを出す基本操作を覚える',
        'まずは手札から、仮面を1枚選んでください。',
        const [GameCard(attribute: CardAttribute.sun, number: 4)],
        const GameCard(attribute: CardAttribute.sun, number: 1),
      ),
      2 => (
        'Lesson 2　属性で勝つ',
        'SUN / MOON / DARKの属性相性を覚える',
        '相手はMOON。SUNはMOONに強いため、今回はSUNが有利です。',
        const [GameCard(attribute: CardAttribute.sun, number: 1)],
        const GameCard(attribute: CardAttribute.moon, number: 5),
      ),
      3 => (
        'Lesson 3　数字で勝つ',
        '同じ属性なら数字で勝負することを覚える',
        '同じSUN同士。数字の大きいカードを選んでください。',
        const [GameCard(attribute: CardAttribute.sun, number: 5)],
        const GameCard(attribute: CardAttribute.sun, number: 2),
      ),
      4 => (
        'Lesson 4　撤退する',
        '撤退でカードを温存できることを覚える',
        '不利な場面です。カードを出した後、撤退を試します。',
        const [GameCard(attribute: CardAttribute.moon, number: 1)],
        const GameCard(attribute: CardAttribute.sun, number: 4),
      ),
      5 => (
        'Lesson 5　奇襲する',
        '奇襲で相手の撤退を阻止できることを覚える',
        'ゼファが撤退する場面です。逃がすか追うかを考えます。',
        const [GameCard(attribute: CardAttribute.moon, number: 4)],
        const GameCard(attribute: CardAttribute.dark, number: 5),
      ),
      6 => (
        'Lesson 6　得点する',
        '勝つと相手の数字が得点になることを覚える',
        '相手のMOON 5をSUNで倒し、得点の仕組みを確認します。',
        const [GameCard(attribute: CardAttribute.sun, number: 1)],
        const GameCard(attribute: CardAttribute.moon, number: 5),
      ),
      _ => (
        'Lesson 7　相手を読む',
        '過去の行動から意図を推理する',
        'ゼファの撤退を手がかりに、次の一手を考えます。',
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
