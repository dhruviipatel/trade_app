import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/trading_repository.dart';
import '../domain/models/stock.dart';
import '../domain/models/trading_models.dart';

class TradingController extends StateNotifier<TradingState> {
  TradingController(this._repository) : super(_initial()) {
    _restore();
    _startFeed();
  }
  final TradingRepository _repository;
  final _random = Random();
  Timer? _timer;
  static const initialBalance = 100000000; // ₹10,00,000 in paise.

  static TradingState _initial() => TradingState(
    quotes: {
      for (final stock in availableStocks)
        stock.symbol: Quote(
          symbol: stock.symbol,
          pricePaise: stock.initialPaise,
          previousPaise: stock.initialPaise,
          updatedAt: DateTime.now(),
        ),
    },
    watchlists: [
      const Watchlist(
        id: 'default',
        name: 'My Watchlist',
        symbols: ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK'],
      ),
    ],
    balancePaise: initialBalance,
    holdings: const [],
    orders: const [],
  );

  Future<void> _restore() async {
    final data = _repository.load();
    if (data != null) {
      try {
        final lists = (data['watchlists'] as List)
            .map((e) => Watchlist.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        final holdings = (data['holdings'] as List)
            .map((e) => Holding.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        final orders = (data['orders'] as List)
            .map(
              (e) => TradeOrder.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList();
        state = state.copyWith(
          watchlists: lists,
          balancePaise: data['balancePaise'] as int,
          holdings: holdings,
          orders: orders,
          ready: true,
        );
      } catch (_) {
        state = state.copyWith(ready: true);
      }
    } else {
      state = state.copyWith(ready: true);
    }
  }

  void _startFeed() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: state.tickIntervalMs), (_) {
      final symbol =
          availableStocks[_random.nextInt(availableStocks.length)].symbol;
      final old = state.quotes[symbol]!;
      // A small random move, rounded to a paise; all arithmetic remains integer-based.
      final movement = _random.nextInt(101) - 50;
      final next = max(1, old.pricePaise + movement);
      final updated = Map<String, Quote>.of(state.quotes);
      updated[symbol] = old.copyWith(
        previousPaise: old.pricePaise,
        pricePaise: next,
        updatedAt: DateTime.now(),
      );
      state = state.copyWith(quotes: updated);
    });
  }

  void setTickRate(int milliseconds) {
    state = state.copyWith(tickIntervalMs: milliseconds);
    _startFeed();
  }

  Future<void> _persist() => _repository.save(
    watchlists: state.watchlists,
    balancePaise: state.balancePaise,
    holdings: state.holdings,
    orders: state.orders,
  );

  void createWatchlist(String name) {
    final clean = name.trim();
    if (clean.isEmpty) return;
    state = state.copyWith(
      watchlists: [
        ...state.watchlists,
        Watchlist(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          name: clean,
          symbols: const [],
        ),
      ],
    );
    _persist();
  }

  void renameWatchlist(String id, String name) {
    final clean = name.trim();
    if (clean.isEmpty) return;
    state = state.copyWith(
      watchlists: [
        for (final w in state.watchlists)
          if (w.id == id) w.copyWith(name: clean) else w,
      ],
    );
    _persist();
  }

  void deleteWatchlist(String id) {
    state = state.copyWith(
      watchlists: state.watchlists.where((w) => w.id != id).toList(),
    );
    _persist();
  }

  void addStock(String id, String symbol) {
    state = state.copyWith(
      watchlists: [
        for (final w in state.watchlists)
          if (w.id == id && !w.symbols.contains(symbol))
            w.copyWith(symbols: [...w.symbols, symbol])
          else
            w,
      ],
    );
    _persist();
  }

  void removeStock(String id, String symbol) {
    state = state.copyWith(
      watchlists: [
        for (final w in state.watchlists)
          if (w.id == id)
            w.copyWith(symbols: w.symbols.where((s) => s != symbol).toList())
          else
            w,
      ],
    );
    _persist();
  }

  void reorderStock(String id, int oldIndex, int newIndex) {
    final lists = state.watchlists.map((w) {
      if (w.id != id) return w;
      final items = [...w.symbols];
      if (newIndex > oldIndex) newIndex -= 1;
      final item = items.removeAt(oldIndex);
      items.insert(newIndex, item);
      return w.copyWith(symbols: items);
    }).toList();
    state = state.copyWith(watchlists: lists);
    _persist();
  }

  String? placeOrder({
    required String symbol,
    required String side,
    required int quantity,
  }) {
    if (quantity <= 0) return 'Quantity must be greater than zero.';
    final quote = state.quotes[symbol];
    if (quote == null) return 'Price is unavailable. Please try again.';
    final total = quote.pricePaise * quantity;
    final current = state.holdings.where((h) => h.symbol == symbol).firstOrNull;
    if (side == 'BUY') {
      if (total > state.balancePaise)
        return 'Insufficient balance. Available: ₹${(state.balancePaise / 100).toStringAsFixed(2)}';
      final oldQty = current?.quantity ?? 0;
      final newQty = oldQty + quantity;
      final average =
          (((current?.averagePaise ?? 0) * oldQty) + total) ~/ newQty;
      final holdings = [
        ...state.holdings.where((h) => h.symbol != symbol),
        Holding(symbol: symbol, quantity: newQty, averagePaise: average),
      ];
      state = state.copyWith(
        balancePaise: state.balancePaise - total,
        holdings: holdings,
      );
    } else {
      if (current == null || current.quantity < quantity)
        return 'You do not have enough shares to sell.';
      final remaining = current.quantity - quantity;
      final holdings = [
        ...state.holdings.where((h) => h.symbol != symbol),
        if (remaining > 0)
          Holding(
            symbol: symbol,
            quantity: remaining,
            averagePaise: current.averagePaise,
          ),
      ];
      state = state.copyWith(
        balancePaise: state.balancePaise + total,
        holdings: holdings,
      );
    }
    final order = TradeOrder(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      symbol: symbol,
      side: side,
      quantity: quantity,
      pricePaise: quote.pricePaise,
      totalPaise: total,
      createdAt: DateTime.now(),
    );
    state = state.copyWith(orders: [order, ...state.orders]);
    _persist();
    return null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}

class TradingState {
  const TradingState({
    required this.quotes,
    required this.watchlists,
    required this.balancePaise,
    required this.holdings,
    required this.orders,
    this.ready = false,
    this.tickIntervalMs = 180,
  });
  final Map<String, Quote> quotes;
  final List<Watchlist> watchlists;
  final int balancePaise;
  final List<Holding> holdings;
  final List<TradeOrder> orders;
  final bool ready;
  final int tickIntervalMs;
  TradingState copyWith({
    Map<String, Quote>? quotes,
    List<Watchlist>? watchlists,
    int? balancePaise,
    List<Holding>? holdings,
    List<TradeOrder>? orders,
    bool? ready,
    int? tickIntervalMs,
  }) => TradingState(
    quotes: quotes ?? this.quotes,
    watchlists: watchlists ?? this.watchlists,
    balancePaise: balancePaise ?? this.balancePaise,
    holdings: holdings ?? this.holdings,
    orders: orders ?? this.orders,
    ready: ready ?? this.ready,
    tickIntervalMs: tickIntervalMs ?? this.tickIntervalMs,
  );
}
