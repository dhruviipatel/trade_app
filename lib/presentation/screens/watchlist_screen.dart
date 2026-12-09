import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/providers.dart';
import '../../domain/models/stock.dart';
import '../widgets/quote_tile.dart';
import 'ticket_screen.dart';

class WatchlistScreen extends ConsumerWidget {
  const WatchlistScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lists = ref.watch(
      tradingControllerProvider.select((s) => s.watchlists),
    );
    final selected = ref.watch(selectedWatchlistProvider);
    final active =
        lists.where((w) => w.id == selected).firstOrNull ??
        (lists.isEmpty ? null : lists.first);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Watchlists'),
        actions: [
          IconButton(
            onPressed: () => _nameDialog(context, ref, 'Create watchlist'),
            icon: const Icon(Icons.add),
            tooltip: 'Create watchlist',
          ),
        ],
      ),
      body: lists.isEmpty
          ? _empty(
              context,
              'No watchlists yet',
              'Create a watchlist to track your favourite stocks.',
            )
          : Column(
              children: [
                SizedBox(
                  height: 58,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      for (final w in lists)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 8,
                          ),
                          child: ChoiceChip(
                            label: Text(w.name),
                            selected: w.id == active?.id,
                            onSelected: (_) =>
                                ref
                                    .read(selectedWatchlistProvider.notifier)
                                    .state = w
                                    .id,
                          ),
                        ),
                    ],
                  ),
                ),
                if (active != null)
                  Expanded(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 8, 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${active.symbols.length} stocks',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Add stocks',
                                onPressed: () =>
                                    _addDialog(context, ref, active.id),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (v) {
                                  if (v == 'rename')
                                    _nameDialog(
                                      context,
                                      ref,
                                      'Rename watchlist',
                                      id: active.id,
                                      initial: active.name,
                                    );
                                  if (v == 'delete')
                                    _confirmDelete(context, ref, active.id);
                                },
                                itemBuilder: (_) => const [
                                  PopupMenuItem(
                                    value: 'rename',
                                    child: Text('Rename'),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: active.symbols.isEmpty
                              ? _empty(
                                  context,
                                  'This watchlist is empty',
                                  'Add stocks using the + button above.',
                                )
                              : ReorderableListView.builder(
                                  itemCount: active.symbols.length,
                                  onReorder: (a, b) => ref
                                      .read(tradingControllerProvider.notifier)
                                      .reorderStock(active.id, a, b),
                                  itemBuilder: (context, i) {
                                    final symbol = active.symbols[i];
                                    return Dismissible(
                                      key: ValueKey('${active.id}-$symbol'),
                                      direction: DismissDirection.endToStart,
                                      background: Container(
                                        color: Colors.red,
                                        alignment: Alignment.centerRight,
                                        padding: const EdgeInsets.only(
                                          right: 20,
                                        ),
                                        child: const Icon(
                                          Icons.delete,
                                          color: Colors.white,
                                        ),
                                      ),
                                      onDismissed: (_) => ref
                                          .read(
                                            tradingControllerProvider.notifier,
                                          )
                                          .removeStock(active.id, symbol),
                                      child: QuoteTile(
                                        key: ValueKey('tile-$symbol'),
                                        symbol: symbol,
                                        onTap: () => Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) =>
                                                TicketScreen(symbol: symbol),
                                          ),
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              tooltip:
                                                  'Remove $symbol from watchlist',
                                              onPressed: () => ref
                                                  .read(
                                                    tradingControllerProvider
                                                        .notifier,
                                                  )
                                                  .removeStock(
                                                    active.id,
                                                    symbol,
                                                  ),
                                              icon: const Icon(
                                                Icons.delete_outline,
                                                color: Colors.red,
                                                size: 15,
                                              ),
                                            ),
                                            const Icon(
                                              Icons.drag_handle,
                                              color: Colors.grey,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _empty(BuildContext context, String title, String subtitle) => Center(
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
  void _nameDialog(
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

  void _addDialog(BuildContext context, WidgetRef ref, String id) {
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

  void _confirmDelete(BuildContext context, WidgetRef ref, String id) {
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
}

final selectedWatchlistProvider = StateProvider<String?>((ref) => 'default');

extension _First<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
