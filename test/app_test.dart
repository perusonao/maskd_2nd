import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maskd_2nd/app/app.dart';

void main() {
  testWidgets('MASKDのホームと縦画面レイアウトを表示する', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: MaskdApp()));

    expect(find.text('MASKD'), findsOneWidget);
    expect(find.byKey(const Key('portrait-app-frame')), findsOneWidget);
    expect(find.byKey(const Key('tutorial-mode')), findsOneWidget);
    expect(find.byKey(const Key('beginner-mode')), findsOneWidget);
    expect(find.byKey(const Key('intermediate-mode')), findsOneWidget);
    expect(find.byKey(const Key('online-mode')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
