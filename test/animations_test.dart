import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lab13/demos/implicit_demo.dart';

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
}
