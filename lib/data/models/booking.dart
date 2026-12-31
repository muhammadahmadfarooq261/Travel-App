import 'destination.dart';

class Booking {
  const Booking({
    required this.id,
    required this.destination,
    required this.checkIn,
    required this.checkOut,
    required this.nights,
    required this.total,
    this.paymentLabel = '',
  });

  final String id;
  final Destination destination;
  final DateTime checkIn;
  final DateTime checkOut;
  final int nights;
  final double total;
  final String paymentLabel;

  /// Short booking reference shown to the user, e.g. ET-482913.
  String get reference =>
      'ET-${id.length > 6 ? id.substring(id.length - 6) : id}';
}
