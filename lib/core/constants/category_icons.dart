import 'package:material_ui/material_ui.dart';

class CategoryIcons {
  CategoryIcons._();

  static IconData of(String category) => switch (category) {
        'Beach' => Icons.beach_access_rounded,
        'Mountain' => Icons.terrain_rounded,
        'City' => Icons.location_city_rounded,
        'Resort' => Icons.hotel_rounded,
        _ => Icons.explore_rounded,
      };
}
