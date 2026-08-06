// Widget tests for the calculator app.
//
// These exercise the real CalculatorApp defined in lib/main.dart by tapping
// on-screen keys and asserting the computed result shown in the display.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:calculator_app/main.dart';

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(FilledButton, label));
  await tester.pump();
}

// The calculator keypad uses fixed-height rows, so the default 800x600 test
// surface overflows. Use a realistic portrait phone size instead.
void _usePhoneSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
}

// The main display uses a distinctive 72px font, which lets us read it
// unambiguously even when the same digits appear on keypad buttons.
String _display(WidgetTester tester) {
  final text = tester.widget<Text>(
    find.byWidgetPredicate((w) => w is Text && w.style?.fontSize == 72),
  );
  return text.data ?? '';
}

void main() {
  testWidgets('addition computes 7 + 3 = 10', (WidgetTester tester) async {
    _usePhoneSurface(tester);
    await tester.pumpWidget(const CalculatorApp());

    await _tap(tester, '7');
    await _tap(tester, '+');
    await _tap(tester, '3');
    await _tap(tester, '=');

    expect(_display(tester), '10');
  });

  testWidgets('division computes 8 ÷ 2 = 4', (WidgetTester tester) async {
    _usePhoneSurface(tester);
    await tester.pumpWidget(const CalculatorApp());

    await _tap(tester, '8');
    await _tap(tester, '÷');
    await _tap(tester, '2');
    await _tap(tester, '=');

    expect(_display(tester), '4');
  });

  testWidgets('multiplication computes 6 × 9 = 54', (WidgetTester tester) async {
    _usePhoneSurface(tester);
    await tester.pumpWidget(const CalculatorApp());

    await _tap(tester, '6');
    await _tap(tester, '×');
    await _tap(tester, '9');
    await _tap(tester, '=');

    expect(_display(tester), '54');
  });
}
