class Watchlist {
  const Watchlist({
    required this.id,
    required this.name,
    required this.symbols,
  });
  final String id;
  final String name;
  final List<String> symbols;
  Watchlist copyWith({String? name, List<String>? symbols}) => Watchlist(
    id: id,
    name: name ?? this.name,
    symbols: symbols ?? this.symbols,
  );
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'symbols': symbols};
  factory Watchlist.fromJson(Map<String, dynamic> json) => Watchlist(
    id: json['id'] as String,
    name: json['name'] as String,
    symbols: List<String>.from(json['symbols'] as List),
  );
}

class Holding {
  const Holding({
    required this.symbol,
    required this.quantity,
    required this.averagePaise,
  });
  final String symbol;
  final int quantity;
  final int averagePaise;
  Map<String, dynamic> toJson() => {
    'symbol': symbol,
    'quantity': quantity,
    'averagePaise': averagePaise,
  };
  factory Holding.fromJson(Map<String, dynamic> json) => Holding(
    symbol: json['symbol'] as String,
    quantity: json['quantity'] as int,
    averagePaise: json['averagePaise'] as int,
  );
}

class TradeOrder {
  const TradeOrder({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.pricePaise,
    required this.totalPaise,
    required this.createdAt,
  });
  final String id, symbol, side;
  final int quantity, pricePaise, totalPaise;
  final DateTime createdAt;
  Map<String, dynamic> toJson() => {
    'id': id,
    'symbol': symbol,
    'side': side,
    'quantity': quantity,
    'pricePaise': pricePaise,
    'totalPaise': totalPaise,
    'createdAt': createdAt.toIso8601String(),
  };
  factory TradeOrder.fromJson(Map<String, dynamic> json) => TradeOrder(
    id: json['id'] as String,
    symbol: json['symbol'] as String,
    side: json['side'] as String,
    quantity: json['quantity'] as int,
    pricePaise: json['pricePaise'] as int,
    totalPaise: json['totalPaise'] as int,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}
