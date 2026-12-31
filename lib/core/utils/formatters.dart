class Formatters {
  Formatters._();

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// May 12, 2026
  static String date(DateTime d) => '${_months[d.month - 1]} ${d.day}, ${d.year}';

  /// May 12 - May 18, 2026
  static String dateRange(DateTime a, DateTime b) =>
      '${_months[a.month - 1]} ${a.day} - ${_months[b.month - 1]} ${b.day}, ${b.year}';

  /// Number of nights between two dates. Uses UTC so daylight-saving
  /// changes can never produce a wrong result.
  static int nights(DateTime checkIn, DateTime checkOut) {
    final a = DateTime.utc(checkIn.year, checkIn.month, checkIn.day);
    final b = DateTime.utc(checkOut.year, checkOut.month, checkOut.day);
    return b.difference(a).inDays;
  }

  static String money(double value, {int decimals = 0}) =>
      '\$${value.toStringAsFixed(decimals)}';
}
