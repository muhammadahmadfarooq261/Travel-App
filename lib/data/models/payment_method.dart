import 'package:material_ui/material_ui.dart';

enum PaymentGroup { pakistan, international }

/// What the user must link before a method can be used.
enum AccountKind { none, mobile, email }

/// A payment option that is not a saved card (wallets, bank, cash...).
class PaymentOption {
  const PaymentOption({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.group,
    this.accountKind = AccountKind.none,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final PaymentGroup group;
  final AccountKind accountKind;

  bool get needsAccount => accountKind != AccountKind.none;
}

class PaymentCatalog {
  PaymentCatalog._();

  static const List<PaymentOption> pakistan = [
    PaymentOption(
      id: 'jazzcash',
      title: 'JazzCash',
      subtitle: 'Pay with your JazzCash mobile account',
      icon: Icons.phone_android_rounded,
      group: PaymentGroup.pakistan,
      accountKind: AccountKind.mobile,
    ),
    PaymentOption(
      id: 'easypaisa',
      title: 'Easypaisa',
      subtitle: 'Pay with your Easypaisa mobile account',
      icon: Icons.account_balance_wallet_rounded,
      group: PaymentGroup.pakistan,
      accountKind: AccountKind.mobile,
    ),
    PaymentOption(
      id: 'bank',
      title: 'Bank transfer',
      subtitle: 'Raast, IBFT or internet banking',
      icon: Icons.account_balance_rounded,
      group: PaymentGroup.pakistan,
    ),
    PaymentOption(
      id: 'cash',
      title: 'Pay at hotel',
      subtitle: 'Cash on arrival',
      icon: Icons.payments_outlined,
      group: PaymentGroup.pakistan,
    ),
  ];

  static const List<PaymentOption> international = [
    PaymentOption(
      id: 'paypal',
      title: 'PayPal',
      subtitle: 'Pay with your PayPal account',
      icon: Icons.account_balance_wallet_outlined,
      group: PaymentGroup.international,
      accountKind: AccountKind.email,
    ),
    PaymentOption(
      id: 'applepay',
      title: 'Apple Pay',
      subtitle: 'Fast checkout on iPhone',
      icon: Icons.phone_iphone_rounded,
      group: PaymentGroup.international,
    ),
    PaymentOption(
      id: 'googlepay',
      title: 'Google Pay',
      subtitle: 'Fast checkout on Android',
      icon: Icons.smartphone_rounded,
      group: PaymentGroup.international,
    ),
  ];

  static List<PaymentOption> get all => [...pakistan, ...international];
}

enum CardBrand { visa, mastercard, amex, unionpay, unknown }

extension CardBrandX on CardBrand {
  String get label => switch (this) {
        CardBrand.visa => 'Visa',
        CardBrand.mastercard => 'Mastercard',
        CardBrand.amex => 'Amex',
        CardBrand.unionpay => 'UnionPay',
        CardBrand.unknown => 'Card',
      };
}

CardBrand detectCardBrand(String digits) {
  if (digits.isEmpty) return CardBrand.unknown;
  if (digits.startsWith('4')) return CardBrand.visa;
  if (digits.startsWith('34') || digits.startsWith('37')) return CardBrand.amex;
  if (digits.startsWith('62')) return CardBrand.unionpay;
  if (digits.length >= 2) {
    final p2 = int.parse(digits.substring(0, 2));
    if (p2 >= 51 && p2 <= 55) return CardBrand.mastercard;
  }
  if (digits.length >= 4) {
    final p4 = int.parse(digits.substring(0, 4));
    if (p4 >= 2221 && p4 <= 2720) return CardBrand.mastercard;
  }
  return CardBrand.unknown;
}

/// Only safe details are stored: never the full number or the CVV.
class SavedCard {
  const SavedCard({
    required this.id,
    required this.brand,
    required this.last4,
    required this.holder,
    required this.expiry,
  });

  final String id;
  final CardBrand brand;
  final String last4;
  final String holder;
  final String expiry;

  String get title => '${brand.label} •••• $last4';
}
