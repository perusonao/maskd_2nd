import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';

class PlayerState {
  const PlayerState({
    required this.hand,
    this.usedCards = const [],
    this.selectedCard,
    this.score = 0,
    this.retreatCardsRemaining = 2,
    this.ambushCardsRemaining = 1,
    this.actionHistory = const [],
  });

  final List<GameCard> hand;
  final List<GameCard> usedCards;
  final GameCard? selectedCard;
  final int score;
  final int retreatCardsRemaining;
  final int ambushCardsRemaining;
  final List<PlayerAction> actionHistory;

  bool get canRetreat => retreatCardsRemaining > 0;
  bool get canAmbush => ambushCardsRemaining > 0;

  PlayerState selectCard(GameCard card) {
    if (!hand.contains(card)) {
      throw StateError('選択したカードは手札にありません');
    }
    return copyWith(hand: [...hand]..remove(card), selectedCard: card);
  }

  PlayerState returnSelectedCard() {
    final card = selectedCard;
    if (card == null) return this;
    return copyWith(
      hand: ([...hand, card]..sort((a, b) => a.number - b.number)),
      clearSelectedCard: true,
    );
  }

  PlayerState useSelectedCard() {
    final card = selectedCard;
    if (card == null) throw StateError('場にカードがありません');
    return copyWith(usedCards: [...usedCards, card], clearSelectedCard: true);
  }

  PlayerState recordAction(PlayerAction action) {
    return copyWith(actionHistory: [...actionHistory, action]);
  }

  PlayerState copyWith({
    List<GameCard>? hand,
    List<GameCard>? usedCards,
    GameCard? selectedCard,
    bool clearSelectedCard = false,
    int? score,
    int? retreatCardsRemaining,
    int? ambushCardsRemaining,
    List<PlayerAction>? actionHistory,
  }) {
    return PlayerState(
      hand: hand ?? this.hand,
      usedCards: usedCards ?? this.usedCards,
      selectedCard: clearSelectedCard
          ? null
          : selectedCard ?? this.selectedCard,
      score: score ?? this.score,
      retreatCardsRemaining:
          retreatCardsRemaining ?? this.retreatCardsRemaining,
      ambushCardsRemaining: ambushCardsRemaining ?? this.ambushCardsRemaining,
      actionHistory: actionHistory ?? this.actionHistory,
    );
  }
}
