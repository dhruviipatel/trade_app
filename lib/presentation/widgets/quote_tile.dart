import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/providers.dart';
import '../../core/formatters.dart';

class QuoteTile extends ConsumerWidget {
  const QuoteTile({super.key, required this.symbol, this.onTap, this.trailing});
  final String symbol;
  final VoidCallback? onTap;
  final Widget? trailing;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quote = ref.watch(quoteProvider(symbol));
    if (quote == null) return const SizedBox.shrink();
    final up = quote.changePaise >= 0;
    final color = up ? const Color(0xff16845b) : const Color(0xffd64c4c);
    return Material(
      type: MaterialType.transparency,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
        title: Text(
          symbol,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: .2,
          ),
        ),
        subtitle: Row(
          children: [
            Icon(
              up ? Icons.trending_up : Icons.trending_down,
              size: 15,
              color: color,
            ),
            const SizedBox(width: 4),
            Text(
              '${signedMoney(quote.changePaise)}  (${percent(quote.changePercent)})',
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              key: ValueKey(quote.updatedAt.microsecondsSinceEpoch),
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 550),
              builder: (context, value, child) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .13 * (1 - value)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: child,
              ),
              child: Text(
                money(quote.pricePaise),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          ],
        ),
      ),
    );
  }
}
