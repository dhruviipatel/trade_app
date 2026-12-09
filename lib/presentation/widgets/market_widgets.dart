import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trade_app/application/providers.dart';

class FeedSettings extends ConsumerWidget {
  const FeedSettings({required this.current});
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
