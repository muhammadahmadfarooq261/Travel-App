import 'package:flutter/foundation.dart';

/// App-wide navigation state (bottom tab + selected explore category).
class NavController {
  NavController._();

  static const int home = 0;
  static const int explore = 1;
  static const int trips = 2;
  static const int profile = 3;

  static final ValueNotifier<int> tabIndex = ValueNotifier<int>(home);
  static final ValueNotifier<String> exploreCategory = ValueNotifier<String>('All');

  static void openExplore({String category = 'All'}) {
    exploreCategory.value = category;
    tabIndex.value = explore;
  }

  static void reset() {
    tabIndex.value = home;
    exploreCategory.value = 'All';
  }
}
