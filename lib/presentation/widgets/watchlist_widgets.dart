import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_app/application/providers.dart';
import 'package:trade_app/domain/models/stock.dart';

Future<bool> confirmRemoveStock(BuildContext context, String symbol) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove stock?'),
        content: Text('Remove $symbol from this watchlist?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    ) ??
    false;

void confirmDelete(BuildContext context, WidgetRef ref, String id) {
  showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Delete watchlist?'),
      content: const Text('This cannot be undone.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            ref.read(tradingControllerProvider.notifier).deleteWatchlist(id);
            Navigator.pop(context);
          },
          child: const Text('Delete'),
        ),
      ],
    ),
  );
}

Widget empty(BuildContext context, String title, String subtitle) => Center(
  child: Padding(
    padding: const EdgeInsets.all(30),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_border, size: 48, color: Colors.grey),
        const SizedBox(height: 12),
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.grey),
        ),
      ],
    ),
  ),
);
void nameDialog(
  BuildContext context,
  WidgetRef ref,
  String title, {
  String? id,
  String initial = '',
}) {
  final c = TextEditingController(text: initial);
  showDialog<void>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(title),
      content: TextField(
        controller: c,
        autofocus: true,
        decoration: const InputDecoration(labelText: 'Watchlist name'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (id == null) {
              ref
                  .read(tradingControllerProvider.notifier)
                  .createWatchlist(c.text);
            } else {
              ref
                  .read(tradingControllerProvider.notifier)
                  .renameWatchlist(id, c.text);
            }
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}

void addDialog(BuildContext context, WidgetRef ref, String id) {
  final existing = ref
      .read(tradingControllerProvider)
      .watchlists
      .firstWhere((w) => w.id == id)
      .symbols;
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          const Padding(
            padding: EdgeInsets.all(18),
            child: Text(
              'Add stocks',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
          ),
          for (final s in availableStocks)
            Card(
              child: ListTile(
                title: Text(s.symbol),
                subtitle: Text(s.name),
                trailing: existing.contains(s.symbol)
                    ? const Icon(Icons.check, color: Colors.green)
                    : const Icon(Icons.add),
                enabled: !existing.contains(s.symbol),
                onTap: () {
                  ref
                      .read(tradingControllerProvider.notifier)
                      .addStock(id, s.symbol);
                  Navigator.pop(context);
                },
              ),
            ),
        ],
      ),
    ),
  );
}
