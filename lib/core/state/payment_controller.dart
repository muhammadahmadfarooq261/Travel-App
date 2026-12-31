import 'package:flutter/foundation.dart';

import '../../data/models/payment_method.dart';

class PaymentController extends ChangeNotifier {
  PaymentController._();

  static final PaymentController instance = PaymentController._();

  static const String defaultId = 'cash';

  final List<SavedCard> _cards = [];

  /// Linked wallet accounts: option id -> phone number / email.
  final Map<String, String> _linked = {};

  String _selectedId = defaultId;

  List<SavedCard> get cards => List.unmodifiable(_cards);
  String get selectedId => _selectedId;

  String? linkedAccount(String optionId) => _linked[optionId];

  /// Text for checkout and booking receipts,
  /// e.g. "Visa .... 4242" or "JazzCash (0300 1234567)".
  String get selectedDescription {
    for (final c in _cards) {
      if (c.id == _selectedId) return c.title;
    }
    for (final o in PaymentCatalog.all) {
      if (o.id == _selectedId) {
        final account = _linked[o.id];
        return account == null ? o.title : '${o.title} ($account)';
      }
    }
    return 'Pay at hotel';
  }

  void select(String id) {
    _selectedId = id;
    notifyListeners();
  }

  void addCard(SavedCard card) {
    _cards.add(card);
    _selectedId = card.id;
    notifyListeners();
  }

  void removeCard(String id) {
    _cards.removeWhere((c) => c.id == id);
    if (_selectedId == id) _selectedId = defaultId;
    notifyListeners();
  }

  /// Links (or updates) a wallet account and selects it.
  void linkAccount(String optionId, String account) {
    _linked[optionId] = account;
    _selectedId = optionId;
    notifyListeners();
  }

  void unlinkAccount(String optionId) {
    _linked.remove(optionId);
    if (_selectedId == optionId) _selectedId = defaultId;
    notifyListeners();
  }
}
