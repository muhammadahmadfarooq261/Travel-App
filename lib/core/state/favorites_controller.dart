import 'package:flutter/foundation.dart';

import '../../data/models/destination.dart';
import '../../data/sources/destination_data.dart';

class FavoritesController extends ChangeNotifier {
  FavoritesController._();

  static final FavoritesController instance = FavoritesController._();

  final Set<String> _ids = {};

  bool isFavorite(String id) => _ids.contains(id);

  int get count => _ids.length;

  List<Destination> get destinations =>
      DestinationData.all.where((d) => _ids.contains(d.id)).toList();

  void toggle(String id) {
    if (!_ids.remove(id)) _ids.add(id);
    notifyListeners();
  }

  void clear() {
    _ids.clear();
    notifyListeners();
  }
}
