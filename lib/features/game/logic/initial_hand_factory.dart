import 'dart:math';

import 'package:maskd_2nd/features/game/models/game_card.dart';

abstract final class InitialHandFactory {
  static List<GameCard> createHand(Random random) {
    final attributes = CardAttribute.values;
    return List.generate(
      6,
      (number) => GameCard(
        attribute: attributes[random.nextInt(attributes.length)],
        number: number,
      ),
      growable: false,
    );
  }
}
