String formatPrice(dynamic raw) {
  double value;
  if (raw is num) {
    value = raw.toDouble();
  } else {
    value = double.tryParse(raw?.toString().trim() ?? '') ?? 0.0;
  }
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(2);
}

String money(dynamic raw) => '\$${formatPrice(raw)}';

String friendlyError(String raw) {
  final String text = raw
      .replaceFirst(RegExp(r'^Exception: '), '')
      .replaceFirst(RegExp(r'^Error: '), '')
      .trim();
  final String lower = text.toLowerCase();
  if (lower.contains('dioexception') ||
      lower.contains('socketexception') ||
      lower.contains('xmlhttprequest') ||
      lower.contains('connection')) {
    return 'The shop could not be reached. Check your connection and try again.';
  }
  if (text.isEmpty) return 'Something went wrong. Please try again.';
  return text.length > 140 ? '${text.substring(0, 140)}…' : text;
}
