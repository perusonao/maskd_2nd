import 'package:maskd_2nd/features/game/logic/cpu/cpu_public_view.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';

abstract interface class CpuStrategy {
  GameCard chooseCard(CpuPublicView view);

  PlayerAction chooseAction(CpuPublicView view);

  bool shouldAmbush(CpuPublicView view);
}
