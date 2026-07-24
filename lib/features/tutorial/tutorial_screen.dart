import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maskd_2nd/features/game/game_screen.dart';
import 'package:maskd_2nd/features/game/models/game_enums.dart';
import 'package:maskd_2nd/features/game/widgets/game_card_widget.dart';
import 'package:maskd_2nd/features/tutorial/tutorial_controller.dart';
import 'package:maskd_2nd/features/tutorial/tutorial_state.dart';
import 'package:maskd_2nd/shared/layout/portrait_app_frame.dart';

class TutorialScreen extends ConsumerWidget {
  const TutorialScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tutorialControllerProvider);
    final controller = ref.read(tutorialControllerProvider.notifier);
    if (state.step == TutorialStep.completed) {
      return _TutorialCompleted(
        onBeginner: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => const GameScreen(mode: GameMode.cpuBeginner),
          ),
        ),
      );
    }

    return PortraitAppFrame(
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
              Expanded(child: LinearProgressIndicator(value: state.lesson / 7)),
              const SizedBox(width: 12),
              Text('${state.lesson}/7'),
            ],
          ),
          const Spacer(),
          Text(
            state.title,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          Text(state.prompt, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GameCardWidget(
                card: state.cpuCard,
                faceDown:
                    state.result == null &&
                    state.step != TutorialStep.chooseAmbush,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text('VS'),
              ),
              GameCardWidget(
                card: state.selectedCard,
                faceDown:
                    state.selectedCard != null &&
                    state.result == null &&
                    !state.cardReturned,
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (state.step == TutorialStep.chooseCard)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: state.playerCards
                  .map(
                    (card) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: GameCardWidget(
                        card: card,
                        onTap: () => controller.selectCard(card),
                      ),
                    ),
                  )
                  .toList(),
            ),
          if (state.step == TutorialStep.chooseRetreat)
            FilledButton(
              onPressed: controller.retreat,
              child: const Text('撤退する'),
            ),
          if (state.step == TutorialStep.chooseAction)
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: controller.freeBattle,
                    child: const Text('決戦'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: state.retreatsRemaining > 0
                        ? controller.freeRetreat
                        : null,
                    child: Text('撤退 (${state.retreatsRemaining})'),
                  ),
                ),
              ],
            ),
          if (state.step == TutorialStep.chooseAmbush)
            FilledButton(
              onPressed: controller.ambush,
              child: const Text('奇襲する'),
            ),
          if (state.step == TutorialStep.result) ...[
            if (state.learning != null)
              DecoratedBox(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(state.learning!, textAlign: TextAlign.center),
                ),
              ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: controller.next,
              child: Text(state.lesson == 7 ? '続ける' : '次へ'),
            ),
          ],
          if (state.lesson == 7 && state.step != TutorialStep.result)
            TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('ヒント'),
                  content: Text(controller.hint),
                ),
              ),
              child: const Text('ヒント'),
            ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _TutorialCompleted extends StatelessWidget {
  const _TutorialCompleted({required this.onBeginner});

  final VoidCallback onBeginner;

  @override
  Widget build(BuildContext context) {
    return PortraitAppFrame(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.workspace_premium, size: 72),
          const SizedBox(height: 16),
          Text('訓練完了', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          const Text('相手の行動を読めれば、勝率は大きく変わります。', textAlign: TextAlign.center),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onBeginner,
              child: const Text('CPU初級へ'),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('ホームへ'),
          ),
        ],
      ),
    );
  }
}
