import 'package:flutter/material.dart';
import 'package:maskd_2nd/app/theme/app_colors.dart';
import 'package:maskd_2nd/features/game/models/game_card.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/game/models/game_state.dart';
import 'package:maskd_2nd/features/game/models/round_record.dart';
import 'package:maskd_2nd/shared/widgets/maskd_chrome.dart';

/// 試合終了画面。ラウンドごとの勝敗・得点と合計を1画面に収める。
class MatchResult extends StatelessWidget {
  const MatchResult({
    required this.state,
    required this.title,
    required this.onHome,
    super.key,
  });

  final GameState state;
  final String title;
  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final lastReason = state.battleResult?.reason;
    return Column(
      children: [
        Expanded(
          child: OrnatePanel(
            highlighted: state.finalOutcome == BattleOutcome.playerWin,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: LayoutBuilder(
              // 行が多くても縮小して、スクロールなしで収める。
              builder: (context, constraints) => FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(
                  width: constraints.maxWidth,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'あなた ${state.player.score} - '
                        '${state.cpu.score} 相手',
                        key: const Key('result-total'),
                        style: const TextStyle(
                          color: AppColors.goldBright,
                          fontWeight: FontWeight.w800,
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const _Row(
                        cells: ['R', 'あなた', '相手', '結果', '得点'],
                        color: AppColors.gold,
                      ),
                      const Divider(color: AppColors.goldDark, height: 6),
                      for (final record in state.history) _record(record),
                      if (lastReason != null) ...[
                        const Divider(color: AppColors.goldDark, height: 10),
                        Text(
                          '最後の決戦：$lastReason',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 7),
        SizedBox(
          width: double.infinity,
          child: MetalActionButton(title: 'ホームへ', onPressed: onHome),
        ),
      ],
    );
  }

  Widget _record(RoundRecord record) {
    final key = Key('result-round-${record.round}');
    final battle = record.battle;
    if (battle == null) {
      return _Row(
        key: key,
        cells: ['${record.round}', '撤退', '撤退', '—', '—'],
        color: AppColors.textMuted,
      );
    }
    String card(GameCard card) => '${card.attribute.label} ${card.number}';
    final (outcome, points, color) = switch (battle.outcome) {
      BattleOutcome.playerWin => (
        '勝ち',
        'あなた +${battle.pointsAwarded}',
        AppColors.goldBright,
      ),
      BattleOutcome.cpuWin => (
        '負け',
        '相手 +${battle.pointsAwarded}',
        const Color(0xFFE06872),
      ),
      BattleOutcome.draw => ('引分', '—', AppColors.textMuted),
    };
    return _Row(
      key: key,
      cells: [
        '${record.round}',
        card(battle.playerCard),
        card(battle.cpuCard),
        outcome,
        battle.doubled ? '$points (2倍)' : points,
      ],
      color: color,
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.cells, required this.color, super.key});

  final List<String> cells;
  final Color color;

  static const _flex = [2, 6, 6, 4, 9];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          for (var i = 0; i < cells.length; i++)
            Expanded(
              flex: _flex[i],
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  cells[i],
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
