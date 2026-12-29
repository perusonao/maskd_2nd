import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maskd_2nd/app/theme/app_colors.dart';
import 'package:maskd_2nd/features/game/logic/cpu/cpu_personality.dart';
import 'package:maskd_2nd/features/game/logic/game_engine.dart';
import 'package:maskd_2nd/features/game/models/battle_result.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/game/models/game_state.dart';
import 'package:maskd_2nd/features/game/state/game_controller.dart';
import 'package:maskd_2nd/features/game/widgets/attribute_help.dart';
import 'package:maskd_2nd/features/game/widgets/candidate_badge.dart';
import 'package:maskd_2nd/features/game/widgets/game_card_widget.dart';
import 'package:maskd_2nd/features/game/widgets/match_result.dart';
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
  int? _scheduledBothRetreatRound;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(gameControllerProvider(widget.mode));
    final controller = ref.read(gameControllerProvider(widget.mode).notifier);
    final cpuName = widget.mode == GameMode.cpuBeginner
        ? CpuPersonality.defensive.displayName
        : CpuPersonality.technical.displayName;
    final reveal = state.battleResult != null;
    final bothRetreated =
        state.phase == GamePhase.roundResult && state.battleResult == null;
    if (bothRetreated && _scheduledBothRetreatRound != state.round) {
      _scheduledBothRetreatRound = state.round;
      Future<void>.delayed(const Duration(milliseconds: 1400), () {
        if (mounted) controller.nextRound();
      });
    }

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
                    finalRound: state.isFinalRound,
                    onHelp: () => showAttributeHelp(context),
                  ),
                  if (state.isFinished)
                    Expanded(
                      child: MatchResult(
                        state: state,
                        title: _finishTitle(state),
                        onHome: () => Navigator.of(context).pop(),
                      ),
                    )
                  else ...[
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
                    _PhaseGuide(state: state, mode: widget.mode),
                    const SizedBox(height: 5),
                    _Actions(
                      state: state,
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

  String _finishTitle(GameState state) => switch (state.finalOutcome) {
    BattleOutcome.playerWin =>
      widget.mode == GameMode.cpuBeginner ? 'ゼファの守りを見抜いた' : 'アルルの企みを読み切った',
    BattleOutcome.cpuWin => '仮面を読み切れなかった',
    _ => '互いの仮面は崩れなかった',
  };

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
    required this.finalRound,
    required this.onHelp,
  });

  final GameMode mode;
  final String cpuName;
  final int round;
  final bool finalRound;
  final VoidCallback onHelp;

  @override
  Widget build(BuildContext context) {
    final difficulty = mode == GameMode.cpuBeginner ? 'CPU 初級' : 'CPU 中級';
    return SizedBox(
      height: 42,
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Align(
              alignment: Alignment.centerLeft,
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
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  finalRound ? '最終ラウンド  得点2倍' : 'DUEL  •  ROUND $round',
                  key: const Key('round-label'),
                  maxLines: 1,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: finalRound ? AppColors.goldBright : AppColors.gold,
                    fontSize: finalRound ? 10 : 9,
                    height: 1.2,
                    fontWeight: finalRound ? FontWeight.w800 : null,
                    letterSpacing: finalRound ? 1 : 2,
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
                      maxLines: 1,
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
            width: 44,
            height: 42,
            child: Tooltip(
              message: '属性相性',
              child: OutlinedButton(
                key: const Key('attribute-help-button'),
                onPressed: onHelp,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.goldBright,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(44, 42),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.help_outline, size: 16),
                      Text(
                        '相性',
                        style: TextStyle(
                          fontSize: 10,
                          height: 1.2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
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
    final candidates = GameEngine.opponentCandidates(
      state,
      viewer: PlayerSide.player,
    );
    return OrnatePanel(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      // 高さが足りない端末では全体を縮小し、はみ出さないようにする。
      child: LayoutBuilder(
        builder: (context, constraints) => FittedBox(
          fit: BoxFit.scaleDown,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: constraints.maxWidth,
              maxWidth: constraints.maxWidth,
              minHeight: constraints.maxHeight,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Text(
                  '相 手',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.gold,
                    letterSpacing: 2,
                  ),
                ),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _AnimatedFieldCard(
                      card:
                          state.cpu.selectedCard ?? state.battleResult?.cpuCard,
                      faceDown: !reveal && state.cpu.selectedCard != null,
                      showNumber: true,
                      fromTop: true,
                    ),
                    if (state.reselectingSide == PlayerSide.player)
                      const Positioned(
                        left: -40,
                        top: 16,
                        child: _FieldStatusLabel(label: '固定中'),
                      ),
                    if (!reveal && candidates.isNotEmpty)
                      Positioned(
                        left: 44,
                        top: 0,
                        child: CandidateBadge(candidates: candidates),
                      ),
                  ],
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
                  card:
                      state.player.selectedCard ??
                      state.battleResult?.playerCard,
                  // 自分のカードは常に表向き。
                  faceDown: false,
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
          ),
        ),
      ),
    );
  }
}

class _FieldStatusLabel extends StatelessWidget {
  const _FieldStatusLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        border: Border.all(color: AppColors.gold),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.goldBright,
          fontSize: 8,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _AnimatedFieldCard extends StatelessWidget {
  const _AnimatedFieldCard({
    required this.card,
    required this.faceDown,
    required this.fromTop,
    this.showNumber = false,
  });

  final bool showNumber;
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
        showNumber: showNumber,
        compact: true,
      ),
    );
  }
}

class _PhaseGuide extends StatelessWidget {
  const _PhaseGuide({required this.state, required this.mode});

  final GameState state;
  final GameMode mode;

  @override
  Widget build(BuildContext context) {
    final isAmbush =
        state.phase == GamePhase.ambushDecision &&
        state.retreatingSide == PlayerSide.cpu;
    final result = state.battleResult;
    final bothRetreated =
        state.phase == GamePhase.roundResult && result == null;
    final reselecting =
        state.phase == GamePhase.selectingCard &&
        state.reselectingSide == PlayerSide.player;
    final (step, title, detail) = switch (state.phase) {
      GamePhase.selectingCard when reselecting => (
        'STEP 1',
        '仮面を選び直せ',
        '相手のカードは場に残っています',
      ),
      GamePhase.selectingCard => ('STEP 1', '仮面を1枚選べ', '相手も同時に1枚選んでいます'),
      GamePhase.selectingAction => (
        'STEP 2',
        '相手の意思を読め',
        state.cpuRepicked ? '相手は撤退して選び直した。今度は来る？' : 'この勝負に来ると思う？',
      ),
      GamePhase.ambushDecision when isAmbush => (
        'SPECIAL',
        '相手が撤退した',
        '奇襲すると、逃げる相手を強制的に決戦へ引き戻せます',
      ),
      GamePhase.ambushDecision => ('WAIT', '相手が判断中…', 'あなたの撤退を奇襲するか考えています'),
      GamePhase.roundResult when bothRetreated => (
        'RESULT',
        '双方が撤退',
        'カードは手札へ戻り、撤退を1回消費しました',
      ),
      GamePhase.roundResult ||
      GamePhase.gameFinished => ('STEP 3', '結果を確認', '勝つと、相手カードの数字が得点になります'),
      _ => ('WAIT', '相手の選択を待っています…', state.message),
    };
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 58),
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
            step,
            style: const TextStyle(
              color: AppColors.gold,
              fontWeight: FontWeight.w800,
              fontSize: 8,
              letterSpacing: 1.8,
            ),
          ),
          Text(
            title,
            key: const Key('phase-title'),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          ),
          Text(
            detail,
            key: const Key('phase-detail'),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 9),
          ),
          if (result != null) _ResultSummary(result: result),
          if (result != null)
            Text(
              result.reason,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.ivory, fontSize: 8),
            ),
          if (mode == GameMode.cpuBeginner &&
              state.phase == GamePhase.roundResult)
            _BeginnerReadFeedback(state: state),
          if (result == null && !bothRetreated)
            Text(
              state.isFinalRound
                  ? '最終ラウンド：勝つと、相手の数字の2倍が得点'
                  : '得点ルール：勝つと、相手カードの数字が得点',
              key: const Key('score-rule'),
              style: const TextStyle(color: AppColors.goldBright, fontSize: 8),
            ),
        ],
      ),
    );
  }
}

class _ResultSummary extends StatelessWidget {
  const _ResultSummary({required this.result});

  final BattleResult result;

  @override
  Widget build(BuildContext context) {
    final playerWon = result.outcome == BattleOutcome.playerWin;
    final cpuWon = result.outcome == BattleOutcome.cpuWin;
    final points = result.outcome == BattleOutcome.draw
        ? '得点なし'
        : '${playerWon ? 'あなた' : '相手'} +${result.pointsAwarded} pt';
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${result.playerCard.attribute.label} ${result.playerCard.number}',
              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700),
            ),
            const Text(
              '  VS  ',
              style: TextStyle(color: AppColors.gold, fontSize: 8),
            ),
            Text(
              '${result.cpuCard.attribute.label} ${result.cpuCard.number}',
              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700),
            ),
            const Text('  •  ', style: TextStyle(color: AppColors.goldDark)),
            Text(
              points,
              key: const Key('points-result'),
              style: TextStyle(
                color: playerWon
                    ? AppColors.goldBright
                    : cpuWon
                    ? AppColors.danger
                    : AppColors.textMuted,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BeginnerReadFeedback extends StatelessWidget {
  const _BeginnerReadFeedback({required this.state});

  final GameState state;

  @override
  Widget build(BuildContext context) {
    final text = switch (state.battleResult?.outcome) {
      BattleOutcome.playerWin => '読みが的中！ ゼファは何を守ろうとした？',
      BattleOutcome.cpuWin => 'ゼファの慎重さを、次の行動から読んでみよう',
      _ => '使った数字と撤退の回数が、次の読みの手がかり',
    };
    return Text(
      text,
      key: const Key('read-feedback'),
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(color: AppColors.goldBright, fontSize: 8),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.state,
    required this.controller,
    required this.onAmbush,
  });

  final GameState state;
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
              subtitle: 'カードを公開して勝負\n勝てば相手の数字を得点',
              icon: Icons.colorize,
              compact: true,
              onPressed: () => controller.chooseAction(PlayerAction.battle),
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: MetalActionButton(
              key: const Key('retreat-button'),
              title: '撤退',
              subtitle:
                  'カードを手札に戻して温存\n残り ×${state.player.retreatCardsRemaining}',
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
              subtitle: '逃げる相手と強制決戦\n残り ×${state.player.ambushCardsRemaining}',
              icon: Icons.flash_on,
              compact: true,
              onPressed: state.player.canAmbush ? onAmbush : null,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: MetalActionButton(
              title: '見逃す',
              subtitle: '相手はカードを選び直す',
              danger: true,
              compact: true,
              onPressed: () => controller.decideAmbush(false),
            ),
          ),
        ],
      );
    }
    if (state.phase == GamePhase.roundResult) {
      if (state.battleResult == null) {
        return const SizedBox(
          height: 42,
          child: Center(
            child: Text(
              '次のラウンドへ…',
              style: TextStyle(color: AppColors.textMuted, fontSize: 10),
            ),
          ),
        );
      }
      return SizedBox(
        width: double.infinity,
        child: MetalActionButton(
          key: const Key('next-round-button'),
          title: '結果を確認して次へ',
          subtitle: '相手の行動を次の読みにつなげる',
          compact: true,
          onPressed: controller.nextRound,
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
      // ラベル + カード(50px)が見切れない高さ。
      height: 70,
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
          const SizedBox(height: 2),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final card in state.player.hand)
                  Expanded(
                    // カードの左右の余白もタップ領域にする。
                    child: GestureDetector(
                      key: Key('hand-cell-${card.number}'),
                      behavior: HitTestBehavior.opaque,
                      excludeFromSemantics: true,
                      onTap: canSelect ? () => onSelect(card) : null,
                      child: Center(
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
          ),
        ],
      ),
    );
  }
}
