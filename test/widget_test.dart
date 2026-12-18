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

  testWidgets('Strobe mode changes frequency and falls back to screen flash',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FiestaBy4kApp());

    expect(find.text('6 Hz'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add_circle_outline_rounded));
    await tester.pump();
    expect(find.text('7 Hz'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.flash_off_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Estroboscopio en pantalla activo'), findsOneWidget);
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

  testWidgets('Letrero LED mode supports speed, size %, brightness, and fullscreen toggle',
      (WidgetTester tester) async {
    await tester.pumpWidget(const FiestaBy4kApp());

    await tester.tap(find.text('Letrero'));
    await tester.pump(const Duration(milliseconds: 250));

    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Velocidad'), findsOneWidget);
    expect(find.text('Brillo 100%'), findsOneWidget);

    // Toggle controls off for fullscreen LED sign visibility
    await tester.tap(find.byIcon(Icons.fullscreen_rounded));
    await tester.pump();
    expect(find.text('Velocidad'), findsNothing);

    // Toggle controls back on
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pump();
    expect(find.text('Brillo 100%'), findsOneWidget);
  });

  testWidgets('All 3 modes render cleanly in mobile portrait and landscape without overflow',
      (WidgetTester tester) async {
    for (final size in const [
      Size(320, 568), // Compact mobile portrait
      Size(390, 844), // Mobile portrait
      Size(844, 390), // Mobile landscape
      Size(640, 320), // Compact mobile landscape
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(const FiestaBy4kApp());
      await tester.pump();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Fiesta'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Letrero'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Estrobo'));
      await tester.pump(const Duration(milliseconds: 250));
      expect(tester.takeException(), isNull);
    }

    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  });
}
