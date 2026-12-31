import 'package:material_ui/material_ui.dart';

import '../../data/models/destination.dart';
import '../../data/sources/destination_data.dart';
import '../utils/formatters.dart';

/// Holds the trip currently being planned (destination + dates + pricing).
class TripController extends ChangeNotifier {
  TripController._() {
    final today = DateUtils.dateOnly(DateTime.now());
    _checkIn = today.add(const Duration(days: 1));
    _checkOut = today.add(const Duration(days: 7));
  }

  static final TripController instance = TripController._();

  static const double taxRate = 0.10;

  Destination _destination = DestinationData.all.first;
  late DateTime _checkIn;
  late DateTime _checkOut;

  Destination get destination => _destination;
  DateTime get checkIn => _checkIn;
  DateTime get checkOut => _checkOut;

  DateTime get today => DateUtils.dateOnly(DateTime.now());

  int get nights => Formatters.nights(_checkIn, _checkOut);
  double get subtotal => nights * _destination.pricePerNight;
  double get discount => 0;
  double get tax => (subtotal - discount) * taxRate;
  double get total => subtotal - discount + tax;

  void selectDestination(Destination destination) {
    _destination = destination;
    notifyListeners();
  }

  void setCheckIn(DateTime date) {
    _checkIn = DateUtils.dateOnly(date);
    // Keep check-out at least one day after check-in.
    if (!_checkOut.isAfter(_checkIn)) {
      _checkOut = _checkIn.add(const Duration(days: 1));
    }
    notifyListeners();
  }

  void setCheckOut(DateTime date) {
    _checkOut = DateUtils.dateOnly(date);
    notifyListeners();
  }
}
