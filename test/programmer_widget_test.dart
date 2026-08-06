import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:calculator_app/src/l10n/app_localizations.dart';
import 'package:calculator_app/src/tools/programmer/programmer_page.dart';
import 'package:calculator_app/src/widgets/calc_button.dart';

String _base(WidgetTester tester, String label) =>
    tester.widget<Text>(find.byKey(Key('base_$label'))).data ?? '';

void main() {
  testWidgets('programmer converts hex FF across bases', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(
      locale: Locale('en'),
      supportedLocales: [Locale('en'), Locale('fa')],
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: ProgrammerPage(),
    ));
    await tester.pumpAndSettle();

    // Switch to hexadecimal so the A–F keys become active.
    await tester.tap(find.text('HEX'));
    await tester.pump();

    await tester.tap(find.widgetWithText(CalcButton, 'F'));
    await tester.pump();
    await tester.tap(find.widgetWithText(CalcButton, 'F'));
    await tester.pump();

    expect(_base(tester, 'HEX'), 'FF');
    expect(_base(tester, 'DEC'), '255');
    expect(_base(tester, 'OCT'), '377');
    expect(_base(tester, 'BIN'), '11111111');

    // Bitwise AND with 0F -> 0F.
    await tester.tap(find.widgetWithText(CalcButton, 'AND'));
    await tester.pump();
    await tester.tap(find.widgetWithText(CalcButton, 'F'));
    await tester.pump();
    await tester.tap(find.widgetWithText(CalcButton, '='));
    await tester.pump();
    expect(_base(tester, 'HEX'), 'F');
    expect(_base(tester, 'DEC'), '15');
  });
}
