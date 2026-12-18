import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:fiesta_by4k/main.dart';

void main() {
  testWidgets('Renders @by4k.app header and 3 minimalist mode buttons',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FiestaBy4kApp());

    expect(find.text('@by4k.app'), findsOneWidget);
    expect(find.text('Estrobo'), findsOneWidget);
    expect(find.text('Fiesta'), findsOneWidget);
    expect(find.text('Letrero'), findsOneWidget);
  });

  testWidgets('Strobe mode allows changing frequency with + and - buttons',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FiestaBy4kApp());

    expect(find.text('6 Hz'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
    await tester.pump();
    expect(find.text('7 Hz'), findsOneWidget);
  });

  testWidgets('Party RGB mode waits for user to press Iniciar',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FiestaBy4kApp());

    await tester.tap(find.text('Fiesta'));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('Iniciar Fiesta RGB'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await tester.pump();
    expect(find.byIcon(Icons.stop_rounded), findsOneWidget);
  });

  testWidgets('Switches to Letrero LED mode with default @by4k.app text',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FiestaBy4kApp());

    await tester.tap(find.text('Letrero'));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Velocidad'), findsOneWidget);
  });
}
