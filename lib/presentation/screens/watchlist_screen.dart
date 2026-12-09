import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/providers.dart';
import '../widgets/quote_tile.dart';
import '../widgets/watchlist_widgets.dart';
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
            onPressed: () => nameDialog(context, ref, 'Create watchlist'),
            icon: const Icon(Icons.add),
            tooltip: 'Create watchlist',
          ),
        ],
      ),
      body: lists.isEmpty
          ? empty(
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
                                    addDialog(context, ref, active.id),
                                icon: const Icon(Icons.add_circle_outline),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (v) {
                                  if (v == 'rename')
                                    nameDialog(
                                      context,
                                      ref,
                                      'Rename watchlist',
                                      id: active.id,
                                      initial: active.name,
                                    );
                                  if (v == 'delete')
                                    confirmDelete(context, ref, active.id);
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
                              ? empty(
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
                                      ),
                                      confirmDismiss: (_) =>
                                          confirmRemoveStock(context, symbol),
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
                                        trailing: const Icon(
                                          Icons.drag_handle,
                                          color: Colors.grey,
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
}

final selectedWatchlistProvider = StateProvider<String?>((ref) => 'default');

extension _First<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
