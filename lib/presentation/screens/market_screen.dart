import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/providers.dart';
import '../../domain/models/stock.dart';
import '../widgets/quote_tile.dart';
import 'ticket_screen.dart';

class MarketScreen extends ConsumerWidget {
  const MarketScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final interval = ref.watch(
      tradingControllerProvider.select((s) => s.tickIntervalMs),
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Market overview'),
        actions: [
          IconButton(
            tooltip: 'Feed settings',
            icon: const Icon(Icons.tune),
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              builder: (_) => _FeedSettings(current: interval),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(Icons.bolt),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'MOCK MARKET FEED  •  Live prices update automatically',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'STOCK',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  'LAST TRADED PRICE',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: availableStocks.length,
              separatorBuilder: (_, __) => const Divider(height: 1, indent: 16),
              itemBuilder: (context, index) {
                final stock = availableStocks[index];
                return QuoteTile(
                  symbol: stock.symbol,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TicketScreen(symbol: stock.symbol),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedSettings extends ConsumerWidget {
  const _FeedSettings({required this.current});
  final int current;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.all(22),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mock feed speed',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text('Shorter interval increases the overall tick rate.'),
        for (final ms in [1000, 500, 180, 20])
          RadioListTile<int>(
            value: ms,
            groupValue: current,
            title: Text(
              ms == 20
                  ? 'Stress test — 50 ticks/sec overall'
                  : ms == 180
                  ? 'Fast — ~5.5 ticks/sec overall'
                  : ms == 500
                  ? 'Normal — 2 ticks/sec overall'
                  : 'Slow — 1 tick/sec overall',
            ),
            onChanged: (v) {
              if (v != null)
                ref.read(tradingControllerProvider.notifier).setTickRate(v);
              Navigator.pop(context);
            },
          ),
      ],
    ),
  );
}
