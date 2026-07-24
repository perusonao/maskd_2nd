enum CardAttribute {
  sun('SUN'),
  moon('MOON'),
  dark('DARK'),
  air('AIR'),
  kaos('KAOS');

  const CardAttribute(this.label);

  final String label;
}

class GameCard {
  const GameCard({required this.attribute, required this.number});

  final CardAttribute attribute;
  final int number;

  String get id => '${attribute.name}-$number';

  @override
  bool operator ==(Object other) =>
      other is GameCard &&
      other.attribute == attribute &&
      other.number == number;

  @override
  int get hashCode => Object.hash(attribute, number);
}
