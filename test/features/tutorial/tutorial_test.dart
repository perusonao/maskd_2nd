import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maskd_2nd/features/game/widgets/game_card_widget.dart';
import 'package:maskd_2nd/features/tutorial/tutorial_screen.dart';

void main() {
  testWidgets('Lesson 1はカード選択後に結果と1つの学びを表示する', (tester) async {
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
    expect(find.textContaining('両者のカードが公開'), findsOneWidget);
    expect(find.text('次へ'), findsOneWidget);
  });
}
