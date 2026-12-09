import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/trading_repository.dart';
import 'trading_controller.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(),
);
final tradingControllerProvider =
    StateNotifierProvider<TradingController, TradingState>(
      (ref) => TradingController(
        TradingRepository(ref.watch(sharedPreferencesProvider)),
      ),
    );
final quoteProvider = Provider.family(
  (ref, String symbol) =>
      ref.watch(tradingControllerProvider.select((s) => s.quotes[symbol])),
);
