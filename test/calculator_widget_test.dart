import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:calculator_app/src/l10n/app_localizations.dart';
import 'package:calculator_app/src/state/favorites_controller.dart';
import 'package:calculator_app/src/state/history_controller.dart';
import 'package:calculator_app/src/state/memory_controller.dart';
import 'package:calculator_app/src/state/secure_vault.dart';
import 'package:calculator_app/src/state/settings_controller.dart';
import 'package:calculator_app/src/tools/calculator/calculator_page.dart';
import 'package:calculator_app/src/widgets/calc_button.dart';

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(CalcButton, label));
  await tester.pump();
}

String _expr(WidgetTester tester) =>
    tester.widget<SelectableText>(find.byKey(const Key('expr'))).data ?? '';

void main() {
  testWidgets('calculator computes and C clears the display', (tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => SettingsController(prefs)),
          ChangeNotifierProvider(create: (_) => HistoryController(prefs)),
          ChangeNotifierProvider(create: (_) => FavoritesController(prefs)),
          ChangeNotifierProvider(create: (_) => MemoryController(SecureVault())),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          supportedLocales: [Locale('en'), Locale('fa')],
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(body: SafeArea(child: CalculatorPage())),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 7 + 3 = 10 (exercises expression parsing + precedence engine).
    await _tap(tester, '7');
    await _tap(tester, '+');
    await _tap(tester, '3');
    await _tap(tester, '=');
    expect(_expr(tester), '10');

    // The C key must reset the display (this was the original bug).
    await _tap(tester, 'C');
    expect(_expr(tester), '0');

    // Parentheses + precedence: (2+3)*4 = 20.
    await _tap(tester, '(');
    await _tap(tester, '2');
    await _tap(tester, '+');
    await _tap(tester, '3');
    await _tap(tester, ')');
    await _tap(tester, '×');
    await _tap(tester, '4');
    await _tap(tester, '=');
    expect(_expr(tester), '20');
  });
}
