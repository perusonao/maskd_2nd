import 'package:flutter/material.dart';
import 'package:maskd_2nd/app/theme/app_colors.dart';
import 'package:maskd_2nd/shared/widgets/maskd_chrome.dart';

Future<void> showAttributeHelp(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const AttributeHelpDialog(),
  );
}

class AttributeHelpDialog extends StatelessWidget {
  const AttributeHelpDialog({super.key, this.tutorial = false});

  final bool tutorial;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: LayoutBuilder(
          // 小さい端末では全体を縮小し、スクロールなしで収める。
          builder: (context, constraints) => FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: constraints.maxWidth,
              child: OrnatePanel(
                highlighted: true,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.hub_outlined, color: AppColors.gold),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            '属性ヘルプ',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        IconButton(
                          key: const Key('attribute-help-close'),
                          tooltip: '閉じる',
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.close,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      '基本の3属性',
                      style: TextStyle(
                        color: AppColors.goldBright,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const AttributeCycleDiagram(),
                    const SizedBox(height: 5),
                    const Text(
                      '矢印の先に強い',
                      style: TextStyle(color: AppColors.gold, fontSize: 11),
                    ),
                    const Divider(color: AppColors.goldDark, height: 22),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'AIR / KAOSは特殊属性',
                        style: TextStyle(
                          color: AppColors.goldBright,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 7),
                    const _RuleLine('AIR', '数字が相手以上なら引き分け、下回れば負け'),
                    const _RuleLine('KAOS', 'AIRには数字に関係なく勝つ'),
                    const _RuleLine('KAOS 0 / 1', '数字5に勝つ'),
                    const _RuleLine('KAOS 5', '数字1に負け、他属性の5に勝つ'),
                    const SizedBox(height: 7),
                    const Text(
                      'それ以外のKAOS戦は数字を比較。\n同数なら非KAOS側が勝ちます。',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10,
                      ),
                    ),
                    const Divider(color: AppColors.goldDark, height: 16),
                    const _RuleLine('配り方', '全属性を1枚ずつ＋基本属性を1枚。同じ属性・数字の札は1枚だけ'),
                    const _RuleLine('看破', '相手の属性は、使用済みと自分の手札から絞れる'),
                    const _RuleLine('最終', '最終ラウンドの決戦は得点2倍'),
                    if (tutorial) ...[
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: MetalActionButton(
                          key: const Key('attribute-guide-ack'),
                          title: 'わかった',
                          compact: true,
                          onPressed: () => Navigator.of(context).pop(),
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
    );
  }
}

class AttributeCycleDiagram extends StatelessWidget {
  const AttributeCycleDiagram({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'SUNはMOONに強い。MOONはDARKに強い。DARKはSUNに強い。',
      child: SizedBox(
        height: 100,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const Positioned(top: 0, child: _AttributeNode('SUN')),
            const Positioned(
              bottom: 0,
              left: 25,
              child: _AttributeNode('DARK'),
            ),
            const Positioned(
              bottom: 0,
              right: 25,
              child: _AttributeNode('MOON'),
            ),
            Positioned(
              top: 28,
              right: 60,
              child: Transform.rotate(
                angle: .65,
                child: const Icon(
                  Icons.arrow_forward,
                  color: AppColors.gold,
                  size: 22,
                ),
              ),
            ),
            Positioned(
              bottom: 6,
              child: Transform.rotate(
                angle: 3.14,
                child: const Icon(
                  Icons.arrow_forward,
                  color: AppColors.gold,
                  size: 22,
                ),
              ),
            ),
            Positioned(
              top: 28,
              left: 60,
              child: Transform.rotate(
                angle: -.65,
                child: const Icon(
                  Icons.arrow_back,
                  color: AppColors.gold,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttributeNode extends StatelessWidget {
  const _AttributeNode(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 74,
      padding: const EdgeInsets.symmetric(vertical: 7),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        border: Border.all(color: AppColors.goldDark),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppColors.goldBright,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _RuleLine extends StatelessWidget {
  const _RuleLine(this.title, this.detail);

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 76,
            child: Text(
              title,
              style: const TextStyle(
                color: AppColors.gold,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ),
          Expanded(child: Text(detail, style: const TextStyle(fontSize: 10))),
        ],
      ),
    );
  }
}
