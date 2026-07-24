import 'dart:math';

import 'package:maskd_2nd/features/game/logic/cpu/beginner_cpu_strategy.dart';
import 'package:maskd_2nd/features/game/logic/cpu/cpu_strategy.dart';
import 'package:maskd_2nd/features/game/logic/cpu/intermediate_cpu_strategy.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';

abstract final class CpuStrategyFactory {
  static CpuStrategy create(GameMode mode, Random random) => switch (mode) {
    GameMode.cpuBeginner => BeginnerCpuStrategy(random),
    GameMode.cpuIntermediate => IntermediateCpuStrategy(random),
  };
}
