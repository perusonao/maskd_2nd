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
    expect(find.byKey(const Key('hand-card-0')), findsOneWidget);
    await tester.tap(find.byKey(const Key('hand-card-0')));
    await tester.pump();

    expect(find.byKey(const Key('battle-button')), findsOneWidget);
    expect(find.byKey(const Key('retreat-button')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('オンライン対戦は準備中と案内する', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaskdApp()));
    await tester.tap(find.byKey(const Key('online-mode')));
    await tester.pump();
    expect(find.text('オンライン対戦は準備中です'), findsOneWidget);
  });
}
