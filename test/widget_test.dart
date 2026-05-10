// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:mothers_day/main.dart';

void main() {
  testWidgets('Mother\'s Day tribute renders', (WidgetTester tester) async {
    await tester.pumpWidget(const MothersDayApp());

    expect(find.text('Happy Mother\'s Day, Mom'), findsOneWidget);
    expect(find.text('Open your letter'), findsOneWidget);

    await tester.tap(find.text('Open your letter'));
    await tester.pump(const Duration(milliseconds: 750));

    expect(find.text('Dear Mom,'), findsOneWidget);
  });
}
