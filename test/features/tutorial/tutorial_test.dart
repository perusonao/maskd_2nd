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

    expect(container.read(tutorialControllerProvider).introPage, 1);
    for (var page = 2; page <= 4; page++) {
      controller.nextIntro();
      expect(container.read(tutorialControllerProvider).introPage, page);
    }
    controller.nextIntro();
    final state = container.read(tutorialControllerProvider);
    expect(state.lesson, 1);
    expect(state.step, TutorialStep.lessonBriefing);
  });

  test('Lesson 2は相性図を確認し、正しい属性を自分で選ぶ', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(tutorialControllerProvider.notifier);
    _startLessons(container);
    _finishCurrentLesson(container);

    controller.beginLesson();
    expect(
      container.read(tutorialControllerProvider).step,
      TutorialStep.attributeGuide,
    );
    controller.acknowledgeAttributeGuide();
    var state = container.read(tutorialControllerProvider);
    controller.selectCard(state.playerCards[1]);
    state = container.read(tutorialControllerProvider);
    expect(state.step, TutorialStep.chooseCard);
    expect(state.prompt, contains('相性'));

    controller.selectCard(state.playerCards.first);
    state = container.read(tutorialControllerProvider);
    expect(state.step, TutorialStep.result);
    expect(state.result!.pointsAwarded, 5);
    expect(resultPageCount(2), 2);
  });

  test('Lesson 4〜7は残数・得点・公開情報の推理を経て完了する', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final controller = container.read(tutorialControllerProvider.notifier);
    _startLessons(container);

    for (var lesson = 1; lesson <= 3; lesson++) {
      _finishCurrentLesson(container);
    }

    controller.beginLesson();
    var state = container.read(tutorialControllerProvider);
    controller.selectCard(state.playerCards.first);
    controller.retreat();
    state = container.read(tutorialControllerProvider);
    expect(state.retreatsRemaining, 1);
    expect(state.cardReturned, isTrue);
    _advanceAllResultPages(container);

    controller.beginLesson();
    state = container.read(tutorialControllerProvider);
    controller.selectCard(state.playerCards.first);
    expect(
      container.read(tutorialControllerProvider).step,
      TutorialStep.ambushStory,
    );
    controller.advanceAmbushStory();
    controller.advanceAmbushStory();
    controller.advanceAmbushStory();
    controller.ambush();
    state = container.read(tutorialControllerProvider);
    expect(state.ambushesRemaining, 0);
    _advanceAllResultPages(container);

    controller.beginLesson();
    state = container.read(tutorialControllerProvider);
    controller.selectCard(state.playerCards.first);
    state = container.read(tutorialControllerProvider);
    expect(state.result!.pointsAwarded, 5);
    expect(state.score, greaterThanOrEqualTo(5));
    _advanceAllResultPages(container);

    controller.beginLesson();
    expect(
      container.read(tutorialControllerProvider).step,
      TutorialStep.readEvidence,
    );
    controller.acknowledgeEvidence();
    controller.answerReadQuiz(ReadQuizChoice.protectStrongCard);
    state = container.read(tutorialControllerProvider);
    expect(state.quizCorrect, isTrue);
    controller.useRead();
    state = container.read(tutorialControllerProvider);
    controller.selectCard(state.playerCards.first);
    controller.battle();
    expect(
      container.read(tutorialControllerProvider).result!.outcome.name,
      'playerWin',
    );
    _advanceAllResultPages(container);
    expect(
      container.read(tutorialControllerProvider).step,
      TutorialStep.completed,
    );
  });

  testWidgets('相性図・特殊属性ヘルプ・全Lessonを360x640で完了できる', (tester) async {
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

      if (lesson == 2) {
        expect(find.text('基本の3属性'), findsOneWidget);
        expect(find.textContaining('AIR / KAOS'), findsOneWidget);
        await tester.tap(find.byKey(const Key('attribute-guide-details')));
        await tester.pumpAndSettle();
        expect(find.text('属性ヘルプ'), findsOneWidget);
        expect(find.textContaining('数字が相手以上なら引き分け'), findsOneWidget);
        await tester.tap(find.byKey(const Key('attribute-help-close')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('attribute-guide-ack')));
        await tester.pump();
      }
      if (lesson == 7) {
        expect(find.text('推理材料'), findsOneWidget);
        expect(find.text('使用済み'), findsOneWidget);
        expect(find.text('残り候補'), findsOneWidget);
        await tester.tap(find.byKey(const Key('evidence-next')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('quiz-protect')));
        await tester.pump();
        expect(find.textContaining('可能性があります'), findsOneWidget);
        await tester.tap(find.byKey(const Key('quiz-use-read')));
        await tester.pump();
      }

      await tester.tap(
        find.byKey(
          Key(switch (lesson) {
            1 => 'tutorial-card-sun-4',
            2 => 'tutorial-card-sun-1',
            3 => 'tutorial-card-sun-5',
            4 => 'tutorial-card-moon-1',
            5 => 'tutorial-card-moon-4',
            6 => 'tutorial-card-sun-1',
            _ => 'tutorial-card-dark-2',
          }),
        ),
      );
      await tester.pump();

      if (lesson == 4) {
        await tester.tap(find.byKey(const Key('tutorial-retreat')));
        await tester.pump();
      } else if (lesson == 5) {
        for (var page = 0; page < 3; page++) {
          await tester.tap(find.byKey(const Key('ambush-story-next')));
          await tester.pump();
        }
        await tester.tap(find.byKey(const Key('tutorial-ambush')));
        await tester.pump();
      } else if (lesson == 7) {
        await tester.tap(find.byKey(const Key('tutorial-read-battle')));
        await tester.pump();
      }

      for (var page = 0; page < resultPageCount(lesson); page++) {
        expect(find.byKey(const Key('lesson-next')), findsOneWidget);
        await tester.tap(find.byKey(const Key('lesson-next')));
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
    }

    expect(find.text('TRAINING COMPLETE'), findsOneWidget);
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
    await tester.tap(find.byKey(const Key('completed-home')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('open-tutorial')), findsOneWidget);
  });
}

void _startLessons(ProviderContainer container) {
  final controller = container.read(tutorialControllerProvider.notifier);
  for (var index = 0; index < 4; index++) {
    controller.nextIntro();
  }
}

void _finishCurrentLesson(ProviderContainer container) {
  final controller = container.read(tutorialControllerProvider.notifier);
  controller.beginLesson();
  var state = container.read(tutorialControllerProvider);
  if (state.step == TutorialStep.attributeGuide) {
    controller.acknowledgeAttributeGuide();
    state = container.read(tutorialControllerProvider);
  }
  controller.selectCard(state.playerCards.first);
  _advanceAllResultPages(container);
}

void _advanceAllResultPages(ProviderContainer container) {
  final controller = container.read(tutorialControllerProvider.notifier);
  final lesson = container.read(tutorialControllerProvider).lesson;
  for (var page = 0; page < resultPageCount(lesson); page++) {
    controller.advanceResult();
  }
}

void _finishTutorial(ProviderContainer container) {
  _startLessons(container);
  for (var lesson = 1; lesson <= 7; lesson++) {
    final controller = container.read(tutorialControllerProvider.notifier);
    controller.beginLesson();
    var state = container.read(tutorialControllerProvider);
    if (lesson == 2) {
      controller.acknowledgeAttributeGuide();
    } else if (lesson == 7) {
      controller.acknowledgeEvidence();
      controller.answerReadQuiz(ReadQuizChoice.protectStrongCard);
      controller.useRead();
    }
    state = container.read(tutorialControllerProvider);
    controller.selectCard(state.playerCards.first);
    if (lesson == 4) {
      controller.retreat();
    } else if (lesson == 5) {
      controller.advanceAmbushStory();
      controller.advanceAmbushStory();
      controller.advanceAmbushStory();
      controller.ambush();
    } else if (lesson == 7) {
      controller.battle();
    }
    _advanceAllResultPages(container);
  }
}
