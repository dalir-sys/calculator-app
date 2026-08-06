import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../engine/angle_mode.dart';
import '../l10n/app_localizations.dart';
import '../state/settings_controller.dart';

class SettingsSheet extends StatelessWidget {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final settings = context.watch<SettingsController>();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.t('settings'), style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 20),
            Text(l.t('theme')),
            const SizedBox(height: 8),
            SegmentedButton<ThemeMode>(
              segments: [
                ButtonSegment(value: ThemeMode.light, label: Text(l.t('light')), icon: const Icon(Icons.light_mode)),
                ButtonSegment(value: ThemeMode.dark, label: Text(l.t('dark')), icon: const Icon(Icons.dark_mode)),
                ButtonSegment(value: ThemeMode.system, label: Text(l.t('system'))),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (s) => context.read<SettingsController>().setThemeMode(s.first),
            ),
            const SizedBox(height: 20),
            Text(l.t('language')),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'en', label: Text('English')),
                ButtonSegment(value: 'fa', label: Text('فارسی')),
              ],
              selected: {settings.locale.languageCode},
              onSelectionChanged: (s) => context.read<SettingsController>().setLocale(Locale(s.first)),
            ),
            const SizedBox(height: 20),
            Text('Angle mode'),
            const SizedBox(height: 8),
            SegmentedButton<AngleMode>(
              segments: AngleMode.values
                  .map((m) => ButtonSegment(value: m, label: Text(m.label)))
                  .toList(),
              selected: {settings.angleMode},
              onSelectionChanged: (s) => context.read<SettingsController>().setAngleMode(s.first),
            ),
          ],
        ),
      ),
    );
  }
}
