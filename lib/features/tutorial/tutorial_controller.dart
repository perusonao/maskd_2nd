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
        prompt: 'このままでは不利です。撤退してください',
      );
      return;
    }
    if (state.lesson == 5) {
      state = state.copyWith(
        selectedCard: card,
        step: TutorialStep.chooseAmbush,
        prompt: 'CPUが撤退しました。奇襲しますか？',
      );
      return;
    }
    if (state.lesson == 7) {
      state = state.copyWith(
        selectedCard: card,
        step: TutorialStep.chooseAction,
        prompt: '決戦するか、カードを温存するか選んでください',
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
      learning: '相手に読まれないため、勝負しない選択も有効です',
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
      learning: '撤退すればカードを温存できます。撤退は負けではありません',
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
      learning: '奇襲は1回だけ使えます',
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
    1 => '相手は高い数字を温存しているかもしれません',
    2 => '撤退は勝負を避けるためだけのものではありません',
    _ => '奇襲を今使うべき局面か考えてみましょう',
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
      prompt: state.lesson == 6 ? '+${result.pointsAwarded}点' : 'あなたの勝ち！',
      learning: _learningFor(state.lesson, result),
    );
  }

  String? _learningFor(int lesson, BattleResult result) => switch (lesson) {
    1 => 'カードを出すと、両者のカードが公開されます',
    2 => 'SUNはMOONに強い',
    3 => '同じ属性なら数字が大きい方が勝ちます',
    6 => '勝者は敗者のカードの数字を得点として獲得します',
    7 => result.reason,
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
        'Lesson 2　属性相性',
        'SUNを出してみましょう',
        const [GameCard(attribute: CardAttribute.sun, number: 1)],
        const GameCard(attribute: CardAttribute.moon, number: 5),
      ),
      3 => (
        'Lesson 3　数字',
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
    return ('Lesson 7　自由対戦 $round/3', '相手の行動を読んで選んでください', cards, cpu);
  }
}
