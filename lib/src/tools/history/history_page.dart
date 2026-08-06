import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../../export/history_export.dart';
import '../../l10n/app_localizations.dart';
import '../../state/history_controller.dart';

/// Full history browser. Pops with the selected expression string when the user
/// chooses "reuse", so the caller can load it back into the input.
class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final history = context.watch<HistoryController>();
    final entries = history.search(_query);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.t('history')),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.download),
            tooltip: l.t('export'),
            onSelected: (v) => _export(context, v, entries),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'pdf', child: Text('Export as PDF')),
              PopupMenuItem(value: 'csv', child: Text('Export as CSV')),
              PopupMenuItem(value: 'txt', child: Text('Export as Text')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: l.t('clear'),
            onPressed: () => context.read<HistoryController>().clear(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l.t('search'),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: entries.isEmpty
                ? Center(child: Text(l.t('noHistory')))
                : ListView.separated(
                    itemCount: entries.length,
                    separatorBuilder: (_, i) => const Divider(height: 1),
                    itemBuilder: (context, i) => _tile(context, entries[i], l),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, HistoryEntry e, AppLocalizations l) {
    return ListTile(
      leading: IconButton(
        icon: Icon(e.pinned ? Icons.push_pin : Icons.push_pin_outlined,
            color: e.pinned ? Theme.of(context).colorScheme.primary : null),
        tooltip: l.t('pin'),
        onPressed: () => context.read<HistoryController>().togglePin(e.id),
      ),
      title: Text(e.expression),
      subtitle: Text('= ${e.result}',
          style: TextStyle(color: Theme.of(context).colorScheme.primary)),
      trailing: PopupMenuButton<String>(
        onSelected: (v) => _action(context, v, e),
        itemBuilder: (_) => [
          PopupMenuItem(value: 'reuse', child: Text(l.t('reuse'))),
          PopupMenuItem(value: 'copy', child: Text(l.t('copy'))),
          PopupMenuItem(value: 'edit', child: Text(l.t('edit'))),
          PopupMenuItem(value: 'delete', child: Text(l.t('delete'))),
        ],
      ),
      onTap: () => Navigator.of(context).pop(e.expression),
    );
  }

  Future<void> _action(BuildContext context, String v, HistoryEntry e) async {
    switch (v) {
      case 'reuse':
        Navigator.of(context).pop(e.expression);
        break;
      case 'copy':
        await Clipboard.setData(ClipboardData(text: e.result));
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Copied')));
        }
        break;
      case 'edit':
        await _editDialog(context, e);
        break;
      case 'delete':
        await context.read<HistoryController>().delete(e.id);
        break;
    }
  }

  Future<void> _editDialog(BuildContext context, HistoryEntry e) async {
    final exprCtrl = TextEditingController(text: e.expression);
    final resCtrl = TextEditingController(text: e.result);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppLocalizations.of(ctx).t('edit')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: exprCtrl, decoration: const InputDecoration(labelText: 'Expression')),
            TextField(controller: resCtrl, decoration: const InputDecoration(labelText: 'Result')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Save')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context
          .read<HistoryController>()
          .edit(e.id, expression: exprCtrl.text, result: resCtrl.text);
    }
  }

  Future<void> _export(BuildContext context, String kind, List<HistoryEntry> entries) async {
    if (kind == 'pdf') {
      await Printing.layoutPdf(onLayout: (_) => buildPdf(entries));
      return;
    }
    final content = kind == 'csv' ? buildCsv(entries) : buildPlainText(entries);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(kind == 'csv' ? 'CSV export' : 'Text export'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(child: SelectableText(content)),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: content));
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Copy to clipboard'),
          ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
        ],
      ),
    );
  }
}
