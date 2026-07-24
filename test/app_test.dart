import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maskd_2nd/app/app.dart';

void main() {
  testWidgets('MASKDのホームと縦画面レイアウトを表示する', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaskdApp()));

    expect(find.text('MASKD'), findsOneWidget);
    expect(find.byKey(const Key('portrait-app-frame')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
