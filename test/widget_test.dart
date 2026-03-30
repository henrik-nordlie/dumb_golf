import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dumb_golf/main.dart';

void main() {
  testWidgets('Setup screen shows course name field and hole count', (WidgetTester tester) async {
    await tester.pumpWidget(const DumbGolfApp());
    await tester.pumpAndSettle();

    expect(find.text('DISC GOLF'), findsOneWidget);
    expect(find.text('18'), findsOneWidget);
    expect(find.text('START GAME'), findsOneWidget);
  });

  testWidgets('Can start a game and see scoring screen', (WidgetTester tester) async {
    await tester.pumpWidget(const DumbGolfApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Maple Hill');
    await tester.tap(find.text('START GAME'));
    await tester.pumpAndSettle();

    expect(find.text('Maple Hill'), findsOneWidget);
    expect(find.text('Hole 1 of 18'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
  });
}
