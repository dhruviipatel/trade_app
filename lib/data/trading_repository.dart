import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models/trading_models.dart';

class TradingRepository {
  TradingRepository(this._prefs);
  final SharedPreferences _prefs;
  static const _key = 'trade_pulse_state_v1';

  Map<String, dynamic>? load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> save({
    required List<Watchlist> watchlists,
    required int balancePaise,
    required List<Holding> holdings,
    required List<TradeOrder> orders,
  }) async {
    await _prefs.setString(
      _key,
      jsonEncode({
        'watchlists': watchlists.map((e) => e.toJson()).toList(),
        'balancePaise': balancePaise,
        'holdings': holdings.map((e) => e.toJson()).toList(),
        'orders': orders.map((e) => e.toJson()).toList(),
      }),
    );
  }
}
