import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'state/favorites_controller.dart';
import 'state/settings_controller.dart';
import 'tools/calculator/calculator_page.dart';
import 'tools/tool_registry.dart';
import 'widgets/settings_sheet.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _open(BuildContext context, ToolInfo tool) {
    Navigator.of(context).push(MaterialPageRoute(builder: tool.builder));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final favorites = context.watch<FavoritesController>();
    final favTools = kTools.where((t) => favorites.isFavorite(t.id)).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(l.t('appTitle')),
        actions: [
          IconButton(
            icon: Icon(context.watch<SettingsController>().themeMode == ThemeMode.dark
                ? Icons.light_mode
                : Icons.dark_mode),
            tooltip: l.t('theme'),
            onPressed: () => context.read<SettingsController>().toggleBrightness(),
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: l.t('settings'),
            onPressed: () => showModalBottomSheet(
              context: context,
              showDragHandle: true,
              builder: (_) => const SettingsSheet(),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 720;
          final quickCalc = Card(
            margin: const EdgeInsets.all(12),
            child: SizedBox(
              height: 460,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
                    child: Row(
                      children: [
                        Text(l.t('calculator'),
                            style: Theme.of(context).textTheme.titleMedium),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.open_in_full),
                          tooltip: l.t('scientific'),
                          onPressed: () => _open(context, kTools[1]),
                        ),
                      ],
                    ),
                  ),
                  const Expanded(child: CalculatorPage()),
                ],
              ),
            ),
          );

          final toolGrid = _toolGrid(context, l, favTools);

          if (wide) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 380, child: quickCalc),
                Expanded(child: SingleChildScrollView(child: toolGrid)),
              ],
            );
          }
          return SingleChildScrollView(
            child: Column(children: [quickCalc, toolGrid]),
          );
        },
      ),
    );
  }

  Widget _toolGrid(BuildContext context, AppLocalizations l, List<ToolInfo> favTools) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (favTools.isNotEmpty) ...[
            Text(l.t('favorites'), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            _grid(context, favTools),
            const SizedBox(height: 20),
          ],
          Text(l.t('tools'), style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _grid(context, kTools),
        ],
      ),
    );
  }

  Widget _grid(BuildContext context, List<ToolInfo> tools) {
    final l = AppLocalizations.of(context);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 180,
        childAspectRatio: 1.1,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: tools.length,
      itemBuilder: (context, i) {
        final tool = tools[i];
        final fav = context.watch<FavoritesController>().isFavorite(tool.id);
        return Card(
          child: InkWell(
            onTap: () => _open(context, tool),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: InkWell(
                      onTap: () => context.read<FavoritesController>().toggle(tool.id),
                      child: Icon(fav ? Icons.star : Icons.star_border,
                          size: 20,
                          color: fav ? Theme.of(context).colorScheme.primary : null),
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(tool.icon, size: 36, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(height: 10),
                        Text(l.t(tool.titleKey), textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
