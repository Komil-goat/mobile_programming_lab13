import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lab13/demos/explicit_demo.dart';
import 'package:lab13/demos/implicit_demo.dart';
import 'package:lab13/demos/staggered_demo.dart';

void main() {
  testWidgets('ImplicitDemo AnimatedContainer animates width on FAB tap', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final midWidth = tester.getSize(find.byType(AnimatedContainer)).width;
    expect(midWidth, greaterThan(100));
    expect(midWidth, lessThan(220));

    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(AnimatedContainer)).width, 220);
  });

  testWidgets('ImplicitDemo FadeTransition inside AnimatedOpacity reaches 1.0', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ImplicitDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    final fadeFinder = find.descendant(
      of: find.byType(AnimatedOpacity),
      matching: find.byType(FadeTransition),
    );
    final fade = tester.widget<FadeTransition>(fadeFinder);
    expect(fade.opacity.value, 1.0);
  });

  testWidgets('ExplicitDemo Forward reaches 50 % after one second', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ExplicitDemo()));

    await tester.tap(find.text('Forward'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('50 %'), findsOneWidget);
  });

  testWidgets('StaggeredDemo animates Container width to 200 on FAB tap', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: StaggeredDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(Container)).width, 200);
  });
}
