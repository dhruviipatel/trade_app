import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/providers.dart';
import '../../core/formatters.dart';
import '../../domain/models/trading_models.dart';
import '../widgets/quote_tile.dart';
import 'ticket_screen.dart';

enum HoldingSort { pnl, symbol, value }

class HoldingsScreen extends ConsumerStatefulWidget {
  const HoldingsScreen({super.key});
  @override
  ConsumerState<HoldingsScreen> createState() => _HoldingsScreenState();
}

class _HoldingsScreenState extends ConsumerState<HoldingsScreen> {
  HoldingSort _sort = HoldingSort.pnl;
  @override
  Widget build(BuildContext context) {
    final holdings = ref.watch(
      tradingControllerProvider.select((s) => s.holdings),
    );
    final quotes = ref.watch(tradingControllerProvider.select((s) => s.quotes));
    final rows = [...holdings];
    int valueOf(Holding h) => (quotes[h.symbol]?.pricePaise ?? 0) * h.quantity;
    int pnlOf(Holding h) => valueOf(h) - h.averagePaise * h.quantity;
    rows.sort(
      (a, b) => switch (_sort) {
        HoldingSort.pnl => pnlOf(b).compareTo(pnlOf(a)),
        HoldingSort.symbol => a.symbol.compareTo(b.symbol),
        HoldingSort.value => valueOf(b).compareTo(valueOf(a)),
      },
    );
    final invested = holdings.fold<int>(
      0,
      (sum, h) => sum + h.averagePaise * h.quantity,
    );
    final current = holdings.fold<int>(
      0,
      (sum, h) => sum + (quotes[h.symbol]?.pricePaise ?? 0) * h.quantity,
    );
    final pnl = current - invested;
    final pnlPct = invested == 0 ? 0.0 : pnl * 100 / invested;
    return Scaffold(
      appBar: AppBar(
        title: const Text('My holdings'),
        actions: [
          PopupMenuButton<HoldingSort>(
            initialValue: _sort,
            onSelected: (v) => setState(() => _sort = v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: HoldingSort.pnl, child: Text('Sort by P&L')),
              PopupMenuItem(
                value: HoldingSort.symbol,
                child: Text('Sort by symbol'),
              ),
              PopupMenuItem(
                value: HoldingSort.value,
                child: Text('Sort by current value'),
              ),
            ],
          ),
        ],
      ),
      body: holdings.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 54,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 12),
                    Text(
                      'No holdings yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Your stocks will appear here after a successful buy order.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PORTFOLIO P&L',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 1,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        signedMoney(pnl),
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: pnl >= 0 ? Colors.green : Colors.red,
                        ),
                      ),
                      Text(
                        percent(pnlPct),
                        style: TextStyle(
                          color: pnl >= 0 ? Colors.green : Colors.red,
                        ),
                      ),
                      const Divider(height: 24),
                      Row(
                        children: [
                          Expanded(child: _metric('Invested', money(invested))),
                          Expanded(
                            child: _metric('Current value', money(current)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 5,
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'STOCK / LIVE PRICE',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        _sort == HoldingSort.symbol
                            ? 'SYMBOL ORDER'
                            : _sort == HoldingSort.value
                            ? 'VALUE ORDER'
                            : 'P&L ORDER',
                        style: const TextStyle(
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
                    itemCount: rows.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final h = rows[i];
                      final q = quotes[h.symbol]!;
                      final value = q.pricePaise * h.quantity;
                      final investedRow = h.averagePaise * h.quantity;
                      final profit = value - investedRow;
                      final pct = investedRow == 0
                          ? 0.0
                          : profit * 100 / investedRow;
                      return Column(
                        children: [
                          QuoteTile(
                            symbol: h.symbol,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TicketScreen(symbol: h.symbol),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${h.quantity} shares  •  Avg ${money(h.averagePaise)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${money(value)}  ',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${signedMoney(profit)} (${percent(pct)})',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: profit >= 0
                                        ? Colors.green
                                        : Colors.red,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _metric(String label, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
      const SizedBox(height: 4),
      Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
      ),
    ],
  );
}
