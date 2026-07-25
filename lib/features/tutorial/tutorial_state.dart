import 'package:maskd_2nd/features/game/models/battle_result.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';

enum TutorialStep {
  chooseCard,
  chooseAction,
  chooseRetreat,
  chooseAmbush,
  result,
  completed,
}

class TutorialState {
  const TutorialState({
    required this.lesson,
    required this.step,
    required this.title,
    required this.prompt,
    required this.playerCards,
    required this.cpuCard,
    this.selectedCard,
    this.result,
    this.learning,
    this.freeRound = 1,
    this.score = 0,
    this.retreatsRemaining = 2,
    this.ambushesRemaining = 1,
    this.cardReturned = false,
  });

  final int lesson;
  final TutorialStep step;
  final String title;
  final String prompt;
  final List<GameCard> playerCards;
  final GameCard? cpuCard;
  final GameCard? selectedCard;
  final BattleResult? result;
  final String? learning;
  final int freeRound;
  final int score;
  final int retreatsRemaining;
  final int ambushesRemaining;
  final bool cardReturned;

  TutorialState copyWith({
    TutorialStep? step,
    String? prompt,
    GameCard? selectedCard,
    BattleResult? result,
    String? learning,
    int? freeRound,
    int? score,
    int? retreatsRemaining,
    int? ambushesRemaining,
    bool? cardReturned,
  }) {
    return TutorialState(
      lesson: lesson,
      step: step ?? this.step,
      title: title,
      prompt: prompt ?? this.prompt,
      playerCards: playerCards,
      cpuCard: cpuCard,
      selectedCard: selectedCard ?? this.selectedCard,
      result: result ?? this.result,
      learning: learning ?? this.learning,
      freeRound: freeRound ?? this.freeRound,
      score: score ?? this.score,
      retreatsRemaining: retreatsRemaining ?? this.retreatsRemaining,
      ambushesRemaining: ambushesRemaining ?? this.ambushesRemaining,
      cardReturned: cardReturned ?? this.cardReturned,
    );
  }
}
