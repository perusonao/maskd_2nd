import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maskd_2nd/features/game/logic/cpu/cpu_personality.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/game/models/game_state.dart';
import 'package:maskd_2nd/features/game/state/game_controller.dart';
import 'package:maskd_2nd/features/game/widgets/game_card_widget.dart';
import 'package:maskd_2nd/features/game/widgets/player_summary.dart';
import 'package:maskd_2nd/shared/layout/portrait_app_frame.dart';

class GameScreen extends ConsumerWidget {
  const GameScreen({required this.mode, super.key});

  final GameMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gameControllerProvider(mode));
    final controller = ref.read(gameControllerProvider(mode).notifier);
    final cpuName = mode == GameMode.cpuBeginner
        ? CpuPersonality.defensive.displayName
        : CpuPersonality.technical.displayName;
    final reveal = state.battleResult != null;

    return PortraitAppFrame(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
      child: Column(
        children: [
          _Header(
            title: mode == GameMode.cpuBeginner ? 'CPU 初級' : 'CPU 中級',
            round: state.round,
          ),
          PlayerSummary(name: cpuName, state: state.cpu, showHandCount: true),
          const Spacer(),
          _Field(state: state, reveal: reveal),
          const Spacer(),
          Text(
            state.message,
            key: const Key('game-message'),
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          _Actions(state: state, controller: controller),
          const SizedBox(height: 6),
          PlayerSummary(name: 'あなた', state: state.player, showHandCount: false),
          const SizedBox(height: 5),
          _Hand(state: state, onSelect: controller.selectCard),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.round});

  final String title;
  final int round;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: Row(
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back),
            tooltip: 'ホームへ戻る',
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          SizedBox(
            width: 48,
            child: Text(
              'R$round',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.state, required this.reveal});

  final GameState state;
  final bool reveal;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Column(
          children: [
            const Text('相手', style: TextStyle(fontSize: 11)),
            const SizedBox(height: 3),
            GameCardWidget(
              card: state.cpu.selectedCard ?? state.battleResult?.cpuCard,
              faceDown: !reveal && state.cpu.selectedCard != null,
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Text('VS', style: Theme.of(context).textTheme.titleLarge),
        ),
        Column(
          children: [
            const Text('あなた', style: TextStyle(fontSize: 11)),
            const SizedBox(height: 3),
            GameCardWidget(
              card: state.player.selectedCard ?? state.battleResult?.playerCard,
              faceDown: !reveal && state.player.selectedCard != null,
            ),
          ],
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.state, required this.controller});

  final GameState state;
  final GameController controller;

  @override
  Widget build(BuildContext context) {
    if (state.phase == GamePhase.selectingAction) {
      return Row(
        children: [
          Expanded(
            child: FilledButton(
              key: const Key('battle-button'),
              onPressed: () => controller.chooseAction(PlayerAction.battle),
              child: const Text('決戦'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton(
              key: const Key('retreat-button'),
              onPressed: state.player.canRetreat
                  ? () => controller.chooseAction(PlayerAction.retreat)
                  : null,
              child: const Text('撤退'),
            ),
          ),
        ],
      );
    }
    if (state.phase == GamePhase.ambushDecision &&
        state.retreatingSide == PlayerSide.cpu) {
      return Row(
        children: [
          Expanded(
            child: FilledButton(
              key: const Key('ambush-button'),
              onPressed: state.player.canAmbush
                  ? () => controller.decideAmbush(true)
                  : null,
              child: const Text('奇襲する'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton(
              onPressed: () => controller.decideAmbush(false),
              child: const Text('温存する'),
            ),
          ),
        ],
      );
    }
    if (state.phase == GamePhase.roundResult) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton(
          key: const Key('next-round-button'),
          onPressed: controller.nextRound,
          child: const Text('次のラウンド'),
        ),
      );
    }
    if (state.phase == GamePhase.gameFinished) {
      final label = switch (state.finalOutcome) {
        BattleOutcome.playerWin =>
          '勝利！ ${state.player.score} - ${state.cpu.score}',
        BattleOutcome.cpuWin => '敗北 ${state.player.score} - ${state.cpu.score}',
        _ => '引き分け ${state.player.score} - ${state.cpu.score}',
      };
      return Column(
        children: [
          Text(label, style: Theme.of(context).textTheme.titleLarge),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('ホームへ'),
          ),
        ],
      );
    }
    return const SizedBox(height: 40);
  }
}

class _Hand extends StatelessWidget {
  const _Hand({required this.state, required this.onSelect});

  final GameState state;
  final ValueChanged<GameCard> onSelect;

  @override
  Widget build(BuildContext context) {
    final canSelect =
        state.phase == GamePhase.selectingCard &&
        state.reselectingSide != PlayerSide.cpu;
    return SizedBox(
      height: 74,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final card in state.player.hand)
            Expanded(
              child: Center(
                child: FittedBox(
                  child: GameCardWidget(
                    key: Key('hand-card-${card.number}'),
                    card: card,
                    compact: true,
                    onTap: canSelect ? () => onSelect(card) : null,
                  ),
                ),
              ),
            ),
          for (var index = state.player.hand.length; index < 6; index++)
            const Expanded(child: SizedBox()),
        ],
      ),
    );
  }
}
