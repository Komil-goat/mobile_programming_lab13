import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lab13/demos/animated_list_demo.dart';
import 'package:lab13/demos/custom_demo.dart';
import 'package:lab13/demos/explicit_demo.dart';
import 'package:lab13/demos/hero_demo.dart';
import 'package:lab13/demos/implicit_demo.dart';
import 'package:lab13/demos/staggered_demo.dart';
import 'package:lab13/widgets/ring_painter.dart';
import 'package:lab13/widgets/wave_painter.dart';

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

  testWidgets('AnimatedListDemo adds Item 4 and removes it on delete tap', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AnimatedListDemo()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('Item 4'), findsOneWidget);

    final deleteButton = find.descendant(
      of: find.ancestor(
        of: find.text('Item 4'),
        matching: find.byType(ListTile),
      ),
      matching: find.byType(IconButton),
    );
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();

    expect(find.text('Item 4'), findsNothing);
  });

  testWidgets('HeroDemo opens HeroDetail with box-0 in app bar', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HeroDemo()));

    await tester.tap(find.byType(Hero).first);
    await tester.pumpAndSettle();

    expect(find.text('box-0'), findsOneWidget);
  });

  test('RingPainter shouldRepaint returns false for same progress and true for different progress', () {
    expect(RingPainter(0.5).shouldRepaint(RingPainter(0.5)), isFalse);
    expect(RingPainter(0.5).shouldRepaint(RingPainter(0.75)), isTrue);
  });

  testWidgets('CustomDemo pumps for one second and contains WavePainter', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CustomDemo()));
    await tester.pump(const Duration(seconds: 1));

    final hasWavePainter = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .any((paint) => paint.painter is WavePainter);
    expect(hasWavePainter, isTrue);
  });
}
