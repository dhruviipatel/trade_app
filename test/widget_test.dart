// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:trade_app/application/providers.dart';
import 'package:trade_app/domain/models/stock.dart';
import 'package:trade_app/presentation/screens/watchlist_screen.dart';
import 'package:trade_app/presentation/widgets/quote_tile.dart';

void main() {
  testWidgets('QuoteTile builds without an existing Material ancestor', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          quoteProvider('TEST').overrideWith(
            (ref) => Quote(
              symbol: 'TEST',
              pricePaise: 10000,
              previousPaise: 9500,
              updatedAt: DateTime(2026),
            ),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(body: QuoteTile(symbol: 'TEST')),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('TEST'), findsOneWidget);
  });

  testWidgets('stock removal requires confirmation', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
        child: const MaterialApp(home: WatchlistScreen()),
      ),
    );
    await tester.pump();

    await tester.drag(
      find.byKey(const ValueKey('default-RELIANCE')),
      const Offset(-400, 0),
    );
    await tester.pump();

    expect(find.text('Remove stock?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pump();

    expect(find.text('4 stocks'), findsOneWidget);
    expect(find.text('RELIANCE'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove RELIANCE from watchlist'));
    await tester.pump();

    expect(find.text('Remove stock?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pump();

    expect(find.text('4 stocks'), findsOneWidget);
    expect(find.text('RELIANCE'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove RELIANCE from watchlist'));
    await tester.pump();
    await tester.tap(find.text('Remove'));
    await tester.pump();

    expect(find.text('3 stocks'), findsOneWidget);
    expect(find.text('RELIANCE'), findsNothing);
    expect(find.text('TCS'), findsOneWidget);
  });
}
