import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maskd_2nd/features/tutorial/tutorial_controller.dart';
import 'package:maskd_2nd/features/game/widgets/game_card_widget.dart';
import 'package:maskd_2nd/features/tutorial/tutorial_screen.dart';

void main() {
  testWidgets('Lesson 1はカード選択と結果だけに集中できる', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: TutorialScreen())),
    );

    expect(find.textContaining('Lesson 1'), findsOneWidget);
    final selectableCard = find.byWidgetPredicate(
      (widget) => widget is GameCardWidget && widget.onTap != null,
    );
    await tester.tap(selectableCard);
    await tester.pump();

    expect(find.text('あなたの勝ち！'), findsOneWidget);
    expect(find.byKey(const Key('tutorial-result-detail')), findsOneWidget);
    expect(find.textContaining('両者のカードが公開'), findsNothing);
    expect(find.text('次へ'), findsOneWidget);
  });

  test('Lesson 4〜7は撤退・奇襲・得点・読みを段階的に説明する', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(tutorialControllerProvider.notifier);

    for (var lesson = 1; lesson <= 3; lesson++) {
      final state = container.read(tutorialControllerProvider);
      controller.selectCard(state.playerCards.first);
      controller.next();
    }

    var state = container.read(tutorialControllerProvider);
    expect(state.lesson, 4);
    controller.selectCard(state.playerCards.first);
    controller.retreat();
    state = container.read(tutorialControllerProvider);
    expect(state.retreatsRemaining, 1);
    expect(state.learning, contains('手札へ戻りました'));
    controller.next();

    state = container.read(tutorialControllerProvider);
    expect(state.lesson, 5);
    controller.selectCard(state.playerCards.first);
    expect(
      container.read(tutorialControllerProvider).prompt,
      contains('奇襲で決戦へ戻せます'),
    );
    controller.ambush();
    state = container.read(tutorialControllerProvider);
    expect(state.ambushesRemaining, 0);
    expect(state.learning, contains('逃げる相手を決戦へ引き戻しました'));
    controller.next();

    state = container.read(tutorialControllerProvider);
    expect(state.lesson, 6);
    controller.selectCard(state.playerCards.first);
    state = container.read(tutorialControllerProvider);
    expect(state.prompt, '相手の5に勝利 → +5 pt');
    expect(state.score, 5);
    controller.next();

    state = container.read(tutorialControllerProvider);
    expect(state.lesson, 7);
    expect(state.title, contains('相手を読む'));
    expect(state.prompt, contains('ゼファは撤退した'));
  });
}
