import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maskd_2nd/app/app.dart';

void main() {
  testWidgets('360x640で初級対戦を開始してカードと行動を選択できる', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: MaskdApp()));
    await tester.tap(find.byKey(const Key('beginner-mode')));
    await tester.pumpAndSettle();

    expect(find.text('CPU 初級'), findsOneWidget);
    expect(find.text('仮面を1枚選べ'), findsOneWidget);
    expect(find.text('相手も同時に1枚選んでいます'), findsOneWidget);
    expect(find.textContaining('相手カードの数字が得点'), findsOneWidget);
    expect(find.byKey(const Key('hand-card-0')), findsOneWidget);
    await tester.tap(find.byKey(const Key('hand-card-0')));
    await tester.pump();

    expect(find.text('相手の意思を読め'), findsOneWidget);
    expect(find.text('この勝負に来ると思う？'), findsOneWidget);
    expect(find.byKey(const Key('battle-button')), findsOneWidget);
    expect(find.byKey(const Key('retreat-button')), findsOneWidget);
    expect(find.textContaining('カードを公開して勝負'), findsOneWidget);
    expect(find.textContaining('カードを手札に戻して温存'), findsOneWidget);
    expect(find.textContaining('残り ×2'), findsOneWidget);
    expect(find.byKey(const Key('attribute-help-button')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('対戦中に属性ヘルプを開いて閉じられる', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: MaskdApp()));
    await tester.tap(find.byKey(const Key('beginner-mode')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('attribute-help-button')));
    await tester.pumpAndSettle();

    expect(find.text('属性ヘルプ'), findsOneWidget);
    expect(find.textContaining('数字が相手以上なら引き分け'), findsOneWidget);
    expect(find.textContaining('同数なら非KAOS側が勝ち'), findsOneWidget);
    await tester.tap(find.byKey(const Key('attribute-help-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('hand-card-0')), findsOneWidget);
  });

  testWidgets('オンライン対戦は準備中と案内する', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaskdApp()));
    await tester.tap(find.byKey(const Key('online-mode')));
    await tester.pump();
    expect(find.text('オンライン対戦は準備中です'), findsOneWidget);
  });
}
