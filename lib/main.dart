import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'application/providers.dart';
import 'presentation/screens/holdings_screen.dart';
import 'presentation/screens/market_screen.dart';
import 'presentation/screens/watchlist_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      child: const TradePulseApp(),
    ),
  );
}

class TradePulseApp extends StatelessWidget {
  const TradePulseApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'TradePulse',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff3156a6),
        brightness: Brightness.light,
      ),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xfff7f8fb),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xfff7f8fb),
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
    ),
    home: const _HomeShell(),
  );
}

class _HomeShell extends StatefulWidget {
  const _HomeShell();
  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  int _index = 0;
  static const _pages = [WatchlistScreen(), MarketScreen(), HoldingsScreen()];
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: IndexedStack(index: _index, children: _pages),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (v) => setState(() => _index = v),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.star_border),
          selectedIcon: Icon(Icons.star),
          label: 'Watchlist',
        ),
        NavigationDestination(icon: Icon(Icons.show_chart), label: 'Markets'),
        NavigationDestination(
          icon: Icon(Icons.account_balance_wallet_outlined),
          label: 'Holdings',
        ),
      ],
    ),
  );
}
