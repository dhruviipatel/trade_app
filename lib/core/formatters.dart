String money(int paise, {bool symbol = true}) {
  final sign = paise < 0 ? '-' : '';
  final value = paise.abs();
  final whole = value ~/ 100;
  final decimal = (value % 100).toString().padLeft(2, '0');
  final digits = whole.toString();
  String grouped;
  if (digits.length <= 3) {
    grouped = digits;
  } else {
    final lastThree = digits.substring(digits.length - 3);
    var prefix = digits.substring(0, digits.length - 3);
    final parts = <String>[];
    while (prefix.length > 2) {
      parts.insert(0, prefix.substring(prefix.length - 2));
      prefix = prefix.substring(0, prefix.length - 2);
    }
    if (prefix.isNotEmpty) parts.insert(0, prefix);
    grouped = '${parts.join(',')},$lastThree';
  }
  return '$sign${symbol ? '₹' : ''}$grouped.$decimal';
}

String signedMoney(int paise) =>
    '${paise >= 0 ? '+' : '-'}${money(paise.abs())}';
String percent(double value) =>
    '${value >= 0 ? '+' : ''}${value.toStringAsFixed(2)}%';
