class Stock {
  const Stock({
    required this.symbol,
    required this.name,
    required this.initialPaise,
  });
  final String symbol;
  final String name;
  final int initialPaise;
}

const availableStocks = <Stock>[
  Stock(symbol: 'RELIANCE', name: 'Reliance Industries', initialPaise: 292450),
  Stock(symbol: 'TCS', name: 'Tata Consultancy Services', initialPaise: 412580),
  Stock(symbol: 'INFY', name: 'Infosys', initialPaise: 184320),
  Stock(symbol: 'HDFCBANK', name: 'HDFC Bank', initialPaise: 172650),
  Stock(symbol: 'ICICIBANK', name: 'ICICI Bank', initialPaise: 128740),
  Stock(symbol: 'SBIN', name: 'State Bank of India', initialPaise: 8425),
  Stock(symbol: 'ITC', name: 'ITC Limited', initialPaise: 4685),
  Stock(symbol: 'LT', name: 'Larsen & Toubro', initialPaise: 356780),
  Stock(symbol: 'BHARTIARTL', name: 'Bharti Airtel', initialPaise: 164250),
  Stock(symbol: 'AXISBANK', name: 'Axis Bank', initialPaise: 119860),
];

class Quote {
  const Quote({
    required this.symbol,
    required this.pricePaise,
    required this.previousPaise,
    required this.updatedAt,
  });
  final String symbol;
  final int pricePaise;
  final int previousPaise;
  final DateTime updatedAt;
  int get changePaise => pricePaise - previousPaise;
  double get changePercent =>
      previousPaise == 0 ? 0 : changePaise * 100 / previousPaise;
  Quote copyWith({int? pricePaise, int? previousPaise, DateTime? updatedAt}) =>
      Quote(
        symbol: symbol,
        pricePaise: pricePaise ?? this.pricePaise,
        previousPaise: previousPaise ?? this.previousPaise,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
