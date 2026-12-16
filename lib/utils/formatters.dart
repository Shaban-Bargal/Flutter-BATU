/// Price formatting shared by every screen.
///
/// The API sends prices as numbers (`22`, `120`) but the cart and the cards
/// must agree on how they read, so all money goes through here. Whole amounts
/// stay whole ("$22"), everything else gets two decimals ("$22.50").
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

/// "$" prefix, kept as its own helper so the currency is changed in one place.
String money(dynamic raw) => '\$${formatPrice(raw)}';

/// Turns a raw exception string into something worth showing a shopper.
/// The cubits surface `state.message` straight from Dio, which reads like
/// "Exception: Error: DioException [connection error]..." in the UI.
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
