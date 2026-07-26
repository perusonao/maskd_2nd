import 'package:maskd_2nd/features/game/models/battle_result.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';

enum TutorialStep {
  intro,
  lessonBriefing,
  chooseCard,
  chooseAction,
  chooseRetreat,
  chooseAmbush,
  readQuiz,
  readQuizResult,
  result,
  completed,
}

enum ReadQuizChoice { protectStrongCard, discardWeakCard }

class TutorialState {
  const TutorialState({
    required this.lesson,
    required this.step,
    required this.title,
    required this.objective,
    required this.prompt,
    required this.playerCards,
    required this.cpuCard,
    this.introPage = 1,
    this.selectedCard,
    this.result,
    this.learning,
    this.score = 0,
    this.retreatsRemaining = 2,
    this.ambushesRemaining = 1,
    this.cardReturned = false,
    this.quizChoice,
  });

  factory TutorialState.intro() => const TutorialState(
    lesson: 0,
    step: TutorialStep.intro,
    title: 'MASKDとは？',
    objective: 'ゲーム全体像を理解する',
    prompt: '相手の行動を読む心理戦ゲーム',
    playerCards: [],
    cpuCard: null,
  );

  final int lesson;
  final TutorialStep step;
  final String title;
  final String objective;
  final String prompt;
  final List<GameCard> playerCards;
  final GameCard? cpuCard;
  final int introPage;
  final GameCard? selectedCard;
  final BattleResult? result;
  final String? learning;
  final int score;
  final int retreatsRemaining;
  final int ambushesRemaining;
  final bool cardReturned;
  final ReadQuizChoice? quizChoice;

  bool get quizCorrect => quizChoice == ReadQuizChoice.protectStrongCard;

  TutorialState copyWith({
    TutorialStep? step,
    String? prompt,
    int? introPage,
    GameCard? selectedCard,
    BattleResult? result,
    String? learning,
    int? score,
    int? retreatsRemaining,
    int? ambushesRemaining,
    bool? cardReturned,
    ReadQuizChoice? quizChoice,
  }) {
    return TutorialState(
      lesson: lesson,
      step: step ?? this.step,
      title: title,
      objective: objective,
      prompt: prompt ?? this.prompt,
      playerCards: playerCards,
      cpuCard: cpuCard,
      introPage: introPage ?? this.introPage,
      selectedCard: selectedCard ?? this.selectedCard,
      result: result ?? this.result,
      learning: learning ?? this.learning,
      score: score ?? this.score,
      retreatsRemaining: retreatsRemaining ?? this.retreatsRemaining,
      ambushesRemaining: ambushesRemaining ?? this.ambushesRemaining,
      cardReturned: cardReturned ?? this.cardReturned,
      quizChoice: quizChoice ?? this.quizChoice,
    );
  }
}
