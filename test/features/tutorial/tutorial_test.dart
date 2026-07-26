import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maskd_2nd/features/game/game_screen.dart';
import 'package:maskd_2nd/features/tutorial/tutorial_controller.dart';
import 'package:maskd_2nd/features/tutorial/tutorial_screen.dart';
import 'package:maskd_2nd/features/tutorial/tutorial_state.dart';

void main() {
  test('INTROはユーザー操作まで進まず、1→4の後にLesson 1へ進む', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(tutorialControllerProvider.notifier);

    var state = container.read(tutorialControllerProvider);
    expect(state.step, TutorialStep.intro);
    expect(state.introPage, 1);

    for (var page = 2; page <= 4; page++) {
      controller.nextIntro();
      state = container.read(tutorialControllerProvider);
      expect(state.step, TutorialStep.intro);
      expect(state.introPage, page);
    }

    controller.nextIntro();
    state = container.read(tutorialControllerProvider);
    expect(state.lesson, 1);
    expect(state.step, TutorialStep.lessonBriefing);
  });

  test('Lesson 1〜7は説明・操作・結果確認を経て完了する', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(tutorialControllerProvider.notifier);

    for (var index = 0; index < 4; index++) {
      controller.nextIntro();
    }

    var state = container.read(tutorialControllerProvider);
    controller.beginLesson();
    controller.selectCard(state.playerCards.first);
    state = container.read(tutorialControllerProvider);
    expect(state.prompt, 'これで仮面を場に出せました。');
    expect(state.step, TutorialStep.result);
    controller.nextLesson();

    state = container.read(tutorialControllerProvider);
    expect(state.lesson, 2);
    expect(state.step, TutorialStep.lessonBriefing);
    controller.beginLesson();
    controller.selectCard(state.playerCards.first);
    state = container.read(tutorialControllerProvider);
    expect(state.learning, 'SUNはMOONに強い。');
    expect(state.result!.pointsAwarded, 5);
    controller.nextLesson();

    state = container.read(tutorialControllerProvider);
    controller.beginLesson();
    controller.selectCard(state.playerCards.first);
    state = container.read(tutorialControllerProvider);
    expect(state.prompt, contains('5 > 2'));
    expect(state.learning, contains('数字が大きい方'));
    controller.nextLesson();

    state = container.read(tutorialControllerProvider);
    expect(state.lesson, 4);
    controller.beginLesson();
    controller.selectCard(state.playerCards.first);
    controller.retreat();
    state = container.read(tutorialControllerProvider);
    expect(state.retreatsRemaining, 1);
    expect(state.prompt, '撤退 ×2 → 撤退 ×1');
    expect(state.cardReturned, isTrue);
    controller.nextLesson();

    state = container.read(tutorialControllerProvider);
    expect(state.lesson, 5);
    controller.beginLesson();
    controller.selectCard(state.playerCards.first);
    controller.ambush();
    state = container.read(tutorialControllerProvider);
    expect(state.ambushesRemaining, 0);
    expect(state.learning, contains('1試合に1回'));
    controller.nextLesson();

    state = container.read(tutorialControllerProvider);
    expect(state.lesson, 6);
    controller.beginLesson();
    controller.selectCard(state.playerCards.first);
    state = container.read(tutorialControllerProvider);
    expect(state.prompt, '相手の5に勝利 → +5 pt');
    expect(state.result!.pointsAwarded, 5);
    expect(state.learning, contains('倒されるリスク'));
    controller.nextLesson();

    state = container.read(tutorialControllerProvider);
    expect(state.lesson, 7);
    controller.beginLesson();
    expect(
      container.read(tutorialControllerProvider).step,
      TutorialStep.readQuiz,
    );
    controller.answerReadQuiz(ReadQuizChoice.protectStrongCard);
    state = container.read(tutorialControllerProvider);
    expect(state.quizCorrect, isTrue);
    expect(state.step, TutorialStep.readQuizResult);
    controller.useRead();
    state = container.read(tutorialControllerProvider);
    controller.selectCard(state.playerCards.first);
    controller.battle();
    state = container.read(tutorialControllerProvider);
    expect(state.prompt, contains('ゼファの守りを見抜いた'));
    expect(state.learning, contains('過去の行動'));
    controller.nextLesson();
    expect(
      container.read(tutorialControllerProvider).step,
      TutorialStep.completed,
    );
  });

  testWidgets('INTROから訓練完了まで操作でき、CPU初級へ遷移できる', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: TutorialScreen())),
    );

    for (var page = 1; page <= 4; page++) {
      expect(find.text('INTRO  $page/4'), findsOneWidget);
      await tester.tap(find.byKey(const Key('intro-next')));
      await tester.pump();
    }

    for (var lesson = 1; lesson <= 7; lesson++) {
      expect(find.text('TRAINING $lesson/7'), findsOneWidget);
      expect(find.text('今回覚えること'), findsOneWidget);
      await tester.tap(find.byKey(const Key('lesson-begin')));
      await tester.pump();

      if (lesson == 7) {
        await tester.tap(find.byKey(const Key('quiz-strong')));
        await tester.pump();
        expect(find.textContaining('READ SUCCESS'), findsWidgets);
        await tester.tap(find.byKey(const Key('use-read')));
        await tester.pump();
      }

      final cardFinder = find.byKey(
        Key(switch (lesson) {
          1 => 'tutorial-card-sun-4',
          2 => 'tutorial-card-sun-1',
          3 => 'tutorial-card-sun-5',
          4 => 'tutorial-card-moon-1',
          5 => 'tutorial-card-moon-4',
          6 => 'tutorial-card-sun-1',
          _ => 'tutorial-card-dark-2',
        }),
      );
      await tester.tap(cardFinder);
      await tester.pump();

      if (lesson == 4) {
        await tester.tap(find.byKey(const Key('tutorial-retreat')));
        await tester.pump();
      } else if (lesson == 5) {
        await tester.tap(find.byKey(const Key('tutorial-ambush')));
        await tester.pump();
      } else if (lesson == 7) {
        await tester.tap(find.byKey(const Key('tutorial-battle')));
        await tester.pump();
      }

      expect(find.byKey(const Key('lesson-next')), findsOneWidget);
      await tester.tap(find.byKey(const Key('lesson-next')));
      await tester.pump();
      expect(tester.takeException(), isNull);
    }

    expect(find.text('TRAINING COMPLETE'), findsOneWidget);
    expect(find.textContaining('相手の思考を読め'), findsOneWidget);
    expect(find.byKey(const Key('completed-home')), findsOneWidget);
    await tester.tap(find.byKey(const Key('completed-beginner')));
    await tester.pumpAndSettle();
    expect(find.byType(GameScreen), findsOneWidget);
  });

  testWidgets('完了画面のホームへで元の画面へ戻れる', (tester) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final subscription = container.listen(
      tutorialControllerProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);
    _finishTutorial(container);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              key: const Key('open-tutorial'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const TutorialScreen()),
              ),
              child: const Text('チュートリアルを開く'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('open-tutorial')));
    await tester.pumpAndSettle();
    expect(find.text('TRAINING COMPLETE'), findsOneWidget);
    await tester.tap(find.byKey(const Key('completed-home')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('open-tutorial')), findsOneWidget);
  });
}

void _finishTutorial(ProviderContainer container) {
  final controller = container.read(tutorialControllerProvider.notifier);
  for (var index = 0; index < 4; index++) {
    controller.nextIntro();
  }
  for (var lesson = 1; lesson <= 7; lesson++) {
    controller.beginLesson();
    if (lesson == 7) {
      controller.answerReadQuiz(ReadQuizChoice.protectStrongCard);
      controller.useRead();
    }
    final state = container.read(tutorialControllerProvider);
    controller.selectCard(state.playerCards.first);
    if (lesson == 4) {
      controller.retreat();
    } else if (lesson == 5) {
      controller.ambush();
    } else if (lesson == 7) {
      controller.battle();
    }
    controller.nextLesson();
  }
}
