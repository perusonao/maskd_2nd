enum GameMode { cpuBeginner, cpuIntermediate }

enum GamePhase {
  selectingCard,
  cardsReady,
  selectingAction,
  retreatResolution,
  ambushDecision,
  resolvingBattle,
  roundResult,
  gameFinished,
}

enum PlayerAction { battle, retreat }

enum PlayerSide { player, cpu }

enum BattleOutcome { playerWin, cpuWin, draw }
