/// Money in one place: "1,299 ج.م", thousands separated, no decimals.
///
/// The same format the buyer app shows, so a seller reading a price on their
/// dashboard sees exactly what the shopper sees.
const String currencyLabel = 'ج.م';

int moneyValue(dynamic raw) {
  if (raw is int) return raw;
  if (raw is double) return raw.round();
  if (raw is String) {
    final String text = raw.trim().replaceAll(',', '');
    final int dot = text.indexOf('.');
    return int.tryParse(dot < 0 ? text : text.substring(0, dot)) ?? 0;
  }
  return 0;
}

String money(dynamic raw) {
  final int n = moneyValue(raw);
  final String digits = n.abs().toString();
  final StringBuffer out = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  return '${n < 0 ? '-' : ''}$out $currencyLabel';
}

String productMoney(dynamic data) => money(data is Map ? data['p_price'] : null);
