import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/l10n/app_localizations.dart';
import 'src/state/favorites_controller.dart';
import 'src/state/history_controller.dart';
import 'src/state/memory_controller.dart';
import 'src/state/secure_vault.dart';
import 'src/state/settings_controller.dart';
import 'src/home_page.dart';
import 'src/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final vault = SecureVault();

  final settings = SettingsController(prefs)..load();
  final history = HistoryController(prefs)..load();
  final favorites = FavoritesController(prefs)..load();
  final memory = MemoryController(vault);
  await memory.load();

  runApp(CalculatorApp(
    settings: settings,
    history: history,
    favorites: favorites,
    memory: memory,
  ));
}

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({
    super.key,
    required this.settings,
    required this.history,
    required this.favorites,
    required this.memory,
  });

  final SettingsController settings;
  final HistoryController history;
  final FavoritesController favorites;
  final MemoryController memory;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: history),
        ChangeNotifierProvider.value(value: favorites),
        ChangeNotifierProvider.value(value: memory),
      ],
      child: Consumer<SettingsController>(
        builder: (context, settings, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (ctx) => AppLocalizations.of(ctx).t('appTitle'),
            theme: buildLightTheme(),
            darkTheme: buildDarkTheme(),
            themeMode: settings.themeMode,
            locale: settings.locale,
            supportedLocales: SettingsController.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const HomePage(),
          );
        },
      ),
    );
  }
}
