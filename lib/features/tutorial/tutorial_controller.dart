import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maskd_2nd/core/analytics/analytics_event.dart';
import 'package:maskd_2nd/core/analytics/analytics_service.dart';
import 'package:maskd_2nd/features/game/logic/battle_rules.dart';
import 'package:maskd_2nd/features/game/models/battle_result.dart';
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
    _analytics
      ..log(AnalyticsEvent.tutorialStarted)
      ..log(AnalyticsEvent.tutorialLessonStarted, {'lesson': 1});
    return _lesson(1);
  }

  void selectCard(GameCard card) {
    if (state.step != TutorialStep.chooseCard) return;
    if (state.lesson == 4) {
      state = state.copyWith(
        selectedCard: card,
        step: TutorialStep.chooseRetreat,
        prompt: '勝てないと思ったら撤退。カードを手札へ戻せます',
      );
      return;
    }
    if (state.lesson == 5) {
      state = state.copyWith(
        selectedCard: card,
        step: TutorialStep.chooseAmbush,
        prompt: 'ゼファが逃げようとしています。奇襲で決戦へ戻せます',
      );
      return;
    }
    if (state.lesson == 7) {
      state = state.copyWith(
        selectedCard: card,
        step: TutorialStep.chooseAction,
        prompt: state.freeRound == 1
            ? 'ゼファは前の勝負を避けた。何を守ろうとした？'
            : '前の行動を手がかりに、決戦か撤退を選んでください',
      );
      return;
    }
    _resolve(card);
  }

  void freeBattle() {
    if (state.lesson != 7 ||
        state.step != TutorialStep.chooseAction ||
        state.selectedCard == null) {
      return;
    }
    _resolve(state.selectedCard!);
  }

  void freeRetreat() {
    if (state.lesson != 7 ||
        state.step != TutorialStep.chooseAction ||
        state.retreatsRemaining == 0) {
      return;
    }
    _analytics.log(AnalyticsEvent.retreatUsed, {'mode': 'tutorial_free'});
    state = state.copyWith(
      step: TutorialStep.result,
      prompt: '撤退してカードを温存しました',
      learning: 'ゼファにも「高い数字を守った？」という手がかりを与えました',
      retreatsRemaining: state.retreatsRemaining - 1,
      cardReturned: true,
    );
  }

  void retreat() {
    if (state.step != TutorialStep.chooseRetreat) return;
    _analytics.log(AnalyticsEvent.retreatUsed, {'mode': 'tutorial'});
    state = state.copyWith(
      step: TutorialStep.result,
      prompt: 'カードが手札へ戻りました',
      learning: 'カードは手札へ戻りました。撤退は残り1回です',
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
    state = state.copyWith(
      step: TutorialStep.result,
      result: result,
      prompt: '奇襲成功！ 強制決戦になりました',
      learning: '逃げる相手を決戦へ引き戻しました。奇襲は残り0回です',
      ambushesRemaining: state.ambushesRemaining - 1,
    );
  }

  void next() {
    if (state.step != TutorialStep.result) return;
    _analytics.log(AnalyticsEvent.tutorialLessonCompleted, {
      'lesson': state.lesson,
    });
    if (state.lesson == 7 && state.freeRound < 3) {
      state = _lesson(
        7,
        freeRound: state.freeRound + 1,
        score: state.score,
        retreatsRemaining: state.retreatsRemaining,
      );
      return;
    }
    if (state.lesson == 7) {
      _analytics.log(AnalyticsEvent.tutorialCompleted);
      state = state.copyWith(step: TutorialStep.completed);
      return;
    }
    final nextLesson = state.lesson + 1;
    _analytics.log(AnalyticsEvent.tutorialLessonStarted, {
      'lesson': nextLesson,
    });
    state = _lesson(nextLesson);
  }

  String get hint => switch (state.freeRound) {
    1 => 'ゼファは慎重です。撤退したなら、高い数字を守った可能性があります',
    2 => '同じ行動が続くとは限りません。使った数字も手がかりです',
    _ => '決戦・撤退の履歴から、次の一手を予想してみましょう',
  };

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
      result: result,
      score: state.score + points,
      prompt: state.lesson == 6
          ? '相手の5に勝利 → +${result.pointsAwarded} pt'
          : result.outcome == BattleOutcome.playerWin
          ? 'あなたの勝ち！'
          : result.outcome == BattleOutcome.cpuWin
          ? 'ゼファの勝ち'
          : '引き分け',
      learning: _learningFor(state.lesson, result),
    );
  }

  String? _learningFor(int lesson, BattleResult result) => switch (lesson) {
    1 => null,
    2 => 'SUNはMOONに強い',
    3 => '同じ属性なら数字が大きい方が勝ちます',
    6 => '勝者は敗者のカードの数字を得点として獲得します',
    7 =>
      state.freeRound == 1 && result.outcome == BattleOutcome.playerWin
          ? 'READ SUCCESS｜撤退から温存カードを予想できました'
          : '答えは一つではありません。行動の履歴が次の読みの手がかりです',
    _ => null,
  };

  TutorialState _lesson(
    int lesson, {
    int freeRound = 1,
    int score = 0,
    int retreatsRemaining = 2,
  }) {
    final data = switch (lesson) {
      1 => (
        'Lesson 1　カードを出す',
        'カードを1枚選んでください',
        const [GameCard(attribute: CardAttribute.sun, number: 4)],
        const GameCard(attribute: CardAttribute.sun, number: 1),
      ),
      2 => (
        'Lesson 2　属性で勝つ',
        'SUNを出してみましょう',
        const [GameCard(attribute: CardAttribute.sun, number: 1)],
        const GameCard(attribute: CardAttribute.moon, number: 5),
      ),
      3 => (
        'Lesson 3　数字で勝つ',
        '同じ属性のカードで勝負します',
        const [GameCard(attribute: CardAttribute.sun, number: 5)],
        const GameCard(attribute: CardAttribute.sun, number: 2),
      ),
      4 => (
        'Lesson 4　撤退',
        '不利なカードを場に出してください',
        const [GameCard(attribute: CardAttribute.moon, number: 1)],
        const GameCard(attribute: CardAttribute.sun, number: 4),
      ),
      5 => (
        'Lesson 5　奇襲',
        'カードを場に出してください',
        const [GameCard(attribute: CardAttribute.moon, number: 4)],
        const GameCard(attribute: CardAttribute.dark, number: 5),
      ),
      6 => (
        'Lesson 6　得点',
        '相手の5に勝ってください',
        const [GameCard(attribute: CardAttribute.kaos, number: 0)],
        const GameCard(attribute: CardAttribute.moon, number: 5),
      ),
      _ => _freeRound(freeRound),
    };
    return TutorialState(
      lesson: lesson,
      step: TutorialStep.chooseCard,
      title: data.$1,
      prompt: data.$2,
      playerCards: data.$3,
      cpuCard: data.$4,
      freeRound: freeRound,
      score: score,
      retreatsRemaining: retreatsRemaining,
    );
  }

  (String, String, List<GameCard>, GameCard) _freeRound(int round) {
    final cards = switch (round) {
      1 => const [
        GameCard(attribute: CardAttribute.dark, number: 2),
        GameCard(attribute: CardAttribute.sun, number: 4),
      ],
      2 => const [
        GameCard(attribute: CardAttribute.air, number: 3),
        GameCard(attribute: CardAttribute.moon, number: 5),
      ],
      _ => const [
        GameCard(attribute: CardAttribute.kaos, number: 1),
        GameCard(attribute: CardAttribute.dark, number: 3),
      ],
    };
    final cpu = switch (round) {
      1 => const GameCard(attribute: CardAttribute.sun, number: 3),
      2 => const GameCard(attribute: CardAttribute.dark, number: 4),
      _ => const GameCard(attribute: CardAttribute.sun, number: 5),
    };
    final prompt = switch (round) {
      1 => '前ラウンド、ゼファは撤退した。何を守ろうとした？',
      2 => 'ゼファが使った数字と行動を思い出してください',
      _ => '読みの手がかりを集め、最後の行動を選んでください',
    };
    return ('Lesson 7　相手を読む $round/3', prompt, cards, cpu);
  }
}
