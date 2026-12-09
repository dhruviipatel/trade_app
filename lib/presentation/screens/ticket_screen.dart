import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/providers.dart';
import '../../core/formatters.dart';
import '../../domain/models/stock.dart';
import 'confirmation_screen.dart';

class TicketScreen extends ConsumerStatefulWidget {
  const TicketScreen({super.key, required this.symbol});
  final String symbol;
  @override
  ConsumerState<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends ConsumerState<TicketScreen> {
  final _quantity = TextEditingController(text: '1');
  String _side = 'BUY';
  String? _error;
  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quote = ref.watch(quoteProvider(widget.symbol));
    final state = ref.watch(tradingControllerProvider);
    final qty = int.tryParse(_quantity.text) ?? 0;
    final value = (quote?.pricePaise ?? 0) * (qty > 0 ? qty : 0);
    final holding = state.holdings
        .where((h) => h.symbol == widget.symbol)
        .firstOrNull;
    final stockName = availableStocks
        .firstWhere((s) => s.symbol == widget.symbol)
        .name;
    return Scaffold(
      appBar: AppBar(title: const Text('Order ticket')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            widget.symbol,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(stockName, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Live market price'),
                  Text(
                    money(quote?.pricePaise ?? 0),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(
                value: 'BUY',
                label: Text('Buy'),
                icon: Icon(Icons.add),
              ),
              ButtonSegment(
                value: 'SELL',
                label: Text('Sell'),
                icon: Icon(Icons.remove),
              ),
            ],
            selected: {_side},
            onSelectionChanged: (s) => setState(() {
              _side = s.first;
              _error = null;
            }),
          ),
          const SizedBox(height: 22),
          TextField(
            controller: _quantity,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Quantity',
              hintText: 'Enter whole shares',
              border: OutlineInputBorder(),
              suffixText: 'shares',
            ),
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: 20),
          _line('Estimated order value', money(value)),
          _line('Available balance', money(state.balancePaise)),
          if (_side == 'SELL')
            _line('Shares available', '${holding?.quantity ?? 0}'),
          const SizedBox(height: 14),
          if (_error != null)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_error!, style: const TextStyle(color: Colors.red)),
            ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () {
              final quantity = int.tryParse(_quantity.text);
              if (quantity == null || quantity <= 0) {
                setState(
                  () => _error =
                      'Enter a valid whole-number quantity greater than zero.',
                );
                return;
              }
              final error = ref
                  .read(tradingControllerProvider.notifier)
                  .placeOrder(
                    symbol: widget.symbol,
                    side: _side,
                    quantity: quantity,
                  );
              if (error != null) {
                setState(() => _error = error);
                return;
              }
              final order = ref.read(tradingControllerProvider).orders.first;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => ConfirmationScreen(order: order),
                ),
              );
            },
            child: Text('Place $_side order'),
          ),
          const SizedBox(height: 10),
          const Text(
            'Orders are simulated and execute at the latest mock price when submitted.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _line(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}
