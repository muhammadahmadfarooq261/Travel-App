import 'package:flutter/foundation.dart';
import '../../data/models/booking.dart';

class BookingsController extends ChangeNotifier {
  BookingsController._();

  static final BookingsController instance = BookingsController._();

  final List<Booking> _bookings = [];

  List<Booking> get bookings => List.unmodifiable(_bookings);

  int get count => _bookings.length;

  void add(Booking booking) {
    _bookings.insert(0, booking);
    notifyListeners();
  }

  void remove(String id) {
    _bookings.removeWhere((b) => b.id == id);
    notifyListeners();
  }
}
