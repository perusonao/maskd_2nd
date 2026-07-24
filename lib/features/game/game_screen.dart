import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maskd_2nd/app/theme/app_colors.dart';
import 'package:maskd_2nd/features/game/logic/cpu/cpu_personality.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/game/models/game_state.dart';
import 'package:maskd_2nd/features/game/state/game_controller.dart';
import 'package:maskd_2nd/features/game/widgets/game_card_widget.dart';
import 'package:maskd_2nd/features/game/widgets/player_summary.dart';
import 'package:maskd_2nd/shared/layout/portrait_app_frame.dart';
import 'package:maskd_2nd/shared/widgets/maskd_chrome.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({required this.mode, super.key});

  final GameMode mode;

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  bool _showAmbushFlash = false;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameControllerProvider(widget.mode));
    final controller = ref.read(gameControllerProvider(widget.mode).notifier);
    final cpuName = widget.mode == GameMode.cpuBeginner
        ? CpuPersonality.defensive.displayName
        : CpuPersonality.technical.displayName;
    final reveal = state.battleResult != null;

    return PortraitAppFrame(
      padding: EdgeInsets.zero,
      child: MaskdBackground(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 5, 10, 7),
              child: Column(
                children: [
                  _Header(
                    mode: widget.mode,
                    cpuName: cpuName,
                    round: state.round,
                  ),
                  PlayerSummary(
                    name: cpuName,
                    state: state.cpu,
                    showHandCount: true,
                  ),
                  const SizedBox(height: 5),
                  Expanded(
                    child: _DuelArena(state: state, reveal: reveal),
                  ),
                  const SizedBox(height: 5),
                  _MessagePanel(state: state, mode: widget.mode),
                  const SizedBox(height: 5),
                  _Actions(
                    state: state,
                    mode: widget.mode,
                    controller: controller,
                    onAmbush: () => _ambush(controller),
                  ),
                  const SizedBox(height: 5),
                  PlayerSummary(
                    name: 'あなた',
                    state: state.player,
                    showHandCount: false,
                  ),
                  const SizedBox(height: 4),
                  _Hand(state: state, onSelect: controller.selectCard),
                ],
              ),
            ),
            IgnorePointer(
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 130),
                opacity: _showAmbushFlash ? 1 : 0,
                child: Container(
                  color: Colors.black.withValues(alpha: .82),
                  alignment: Alignment.center,
                  child: OrnatePanel(
                    highlighted: true,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 34,
                      vertical: 22,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.flash_on,
                          color: AppColors.goldBright,
                          size: 42,
                        ),
                        Text(
                          'AMBUSH',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: AppColors.goldBright,
                                fontSize: 27,
                                letterSpacing: 5,
                              ),
                        ),
                        const Text('奇 襲'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _ambush(GameController controller) async {
    setState(() => _showAmbushFlash = true);
    await Future<void>.delayed(const Duration(milliseconds: 420));
    if (!mounted) return;
    controller.decideAmbush(true);
    setState(() => _showAmbushFlash = false);
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.mode,
    required this.cpuName,
    required this.round,
  });

  final GameMode mode;
  final String cpuName;
  final int round;

  @override
  Widget build(BuildContext context) {
    final difficulty = mode == GameMode.cpuBeginner ? 'CPU 初級' : 'CPU 中級';
    return SizedBox(
      height: 42,
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: IconButton(
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(
                Icons.arrow_back,
                size: 19,
                color: AppColors.textMuted,
              ),
              tooltip: 'ホームへ戻る',
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'DUEL  •  ROUND $round',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.gold,
                    fontSize: 9,
                    letterSpacing: 2,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        cpuName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(
                          context,
                        ).textTheme.titleMedium?.copyWith(fontSize: 13),
                      ),
                    ),
                    const Text(
                      '  /  ',
                      style: TextStyle(color: AppColors.goldDark, fontSize: 10),
                    ),
                    Text(
                      difficulty,
                      style: Theme.of(
                        context,
                      ).textTheme.labelSmall?.copyWith(fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            width: 36,
            child: Icon(
              mode == GameMode.cpuBeginner
                  ? Icons.shield_outlined
                  : Icons.auto_awesome_outlined,
              color: AppColors.gold,
              size: 21,
            ),
          ),
        ],
      ),
    );
  }
}

class _DuelArena extends StatelessWidget {
  const _DuelArena({required this.state, required this.reveal});

  final GameState state;
  final bool reveal;

  @override
  Widget build(BuildContext context) {
    return OrnatePanel(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(
            '相 手',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.gold,
              letterSpacing: 2,
            ),
          ),
          _AnimatedFieldCard(
            card: state.cpu.selectedCard ?? state.battleResult?.cpuCard,
            faceDown: !reveal && state.cpu.selectedCard != null,
            fromTop: true,
          ),
          Row(
            children: [
              const Expanded(child: Divider(color: AppColors.goldDark)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'VS',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.goldBright,
                    fontSize: 17,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
              const Expanded(child: Divider(color: AppColors.goldDark)),
            ],
          ),
          _AnimatedFieldCard(
            card: state.player.selectedCard ?? state.battleResult?.playerCard,
            faceDown: !reveal && state.player.selectedCard != null,
            fromTop: false,
          ),
          Text(
            'あ な た',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.gold,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedFieldCard extends StatelessWidget {
  const _AnimatedFieldCard({
    required this.card,
    required this.faceDown,
    required this.fromTop,
  });

  final GameCard? card;
  final bool faceDown;
  final bool fromTop;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeOutBack,
      transitionBuilder: (child, animation) => SlideTransition(
        position: Tween(
          begin: Offset(0, fromTop ? -.35 : .35),
          end: Offset.zero,
        ).animate(animation),
        child: FadeTransition(opacity: animation, child: child),
      ),
      child: GameCardWidget(
        key: ValueKey('$card-$faceDown'),
        card: card,
        faceDown: faceDown,
        compact: true,
      ),
    );
  }
}

class _MessagePanel extends StatelessWidget {
  const _MessagePanel({required this.state, required this.mode});

  final GameState state;
  final GameMode mode;

  @override
  Widget build(BuildContext context) {
    final isAmbush =
        state.phase == GamePhase.ambushDecision &&
        state.retreatingSide == PlayerSide.cpu;
    var message = state.message;
    if (isAmbush) {
      message = '相手が撤退した\nこの仮面を逃がすか？';
    }
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 36),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: isAmbush
            ? AppColors.danger.withValues(alpha: .24)
            : AppColors.surface,
        border: Border.all(
          color: isAmbush ? AppColors.gold : AppColors.goldDark,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            message,
            key: const Key('game-message'),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
          ),
          if (mode == GameMode.cpuBeginner &&
              state.phase == GamePhase.roundResult &&
              state.battleResult?.outcome == BattleOutcome.playerWin)
            const Text(
              'ゼファの守りを見抜いた',
              style: TextStyle(color: AppColors.goldBright, fontSize: 9),
            ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.state,
    required this.mode,
    required this.controller,
    required this.onAmbush,
  });

  final GameState state;
  final GameMode mode;
  final GameController controller;
  final VoidCallback onAmbush;

  @override
  Widget build(BuildContext context) {
    if (state.phase == GamePhase.selectingAction) {
      return Row(
        children: [
          Expanded(
            child: MetalActionButton(
              key: const Key('battle-button'),
              title: '決戦',
              subtitle: '勝負を決する',
              icon: Icons.colorize,
              compact: true,
              onPressed: () => controller.chooseAction(PlayerAction.battle),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: MetalActionButton(
              key: const Key('retreat-button'),
              title: '撤退 ×${state.player.retreatCardsRemaining}',
              subtitle: 'カードを温存する',
              icon: Icons.smoke_free_outlined,
              danger: true,
              compact: true,
              onPressed: state.player.canRetreat
                  ? () => controller.chooseAction(PlayerAction.retreat)
                  : null,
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
            child: MetalActionButton(
              key: const Key('ambush-button'),
              title: '奇襲する',
              subtitle: '残り${state.player.ambushCardsRemaining}回',
              icon: Icons.flash_on,
              compact: true,
              onPressed: state.player.canAmbush ? onAmbush : null,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: MetalActionButton(
              title: '見逃す',
              subtitle: '奇襲を温存する',
              danger: true,
              compact: true,
              onPressed: () => controller.decideAmbush(false),
            ),
          ),
        ],
      );
    }
    if (state.phase == GamePhase.roundResult) {
      return SizedBox(
        width: double.infinity,
        child: MetalActionButton(
          key: const Key('next-round-button'),
          title: '次のラウンド',
          compact: true,
          onPressed: controller.nextRound,
        ),
      );
    }
    if (state.phase == GamePhase.gameFinished) {
      final won = state.finalOutcome == BattleOutcome.playerWin;
      final label = switch (state.finalOutcome) {
        BattleOutcome.playerWin =>
          mode == GameMode.cpuBeginner ? 'ゼファの守りを見抜いた' : 'アルルの企みを読み切った',
        BattleOutcome.cpuWin => '仮面を読み切れなかった',
        _ => '互いの仮面は崩れなかった',
      };
      return OrnatePanel(
        highlighted: won,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${state.player.score} - ${state.cpu.score}',
                    style: const TextStyle(
                      color: AppColors.goldBright,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'ホームへ',
                style: TextStyle(color: AppColors.textMuted),
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox(height: 42);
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
      height: 59,
      child: Column(
        children: [
          Text(
            canSelect ? '手札  •  仮面を選べ' : '手札',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: canSelect ? AppColors.gold : AppColors.textMuted,
              fontSize: 9,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 3),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final card in state.player.hand)
                  Expanded(
                    child: Center(
                      child: GameCardWidget(
                        key: Key('hand-card-${card.number}'),
                        card: card,
                        compact: true,
                        onTap: canSelect ? () => onSelect(card) : null,
                      ),
                    ),
                  ),
                for (var index = state.player.hand.length; index < 6; index++)
                  const Expanded(child: SizedBox()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
