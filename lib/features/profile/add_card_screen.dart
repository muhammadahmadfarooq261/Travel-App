import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_colors.dart';
import '../../core/state/payment_controller.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/models/payment_method.dart';


class AddCardScreen extends StatefulWidget {
  const AddCardScreen({super.key});

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _number = TextEditingController();
  final _holder = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();

  @override
  void dispose() {
    _number.dispose();
    _holder.dispose();
    _expiry.dispose();
    _cvv.dispose();
    super.dispose();
  }

  String get _digits => _number.text.replaceAll(RegExp(r'\D'), '');
  CardBrand get _brand => detectCardBrand(_digits);

  bool _luhnValid(String digits) {
    var sum = 0;
    var alternate = false;
    for (var i = digits.length - 1; i >= 0; i--) {
      var n = int.parse(digits[i]);
      if (alternate) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      alternate = !alternate;
    }
    return sum % 10 == 0;
  }

  String _maskedNumber() {
    final padded = _digits.padRight(16, '\u2022');
    return [for (var i = 0; i < 16; i += 4) padded.substring(i, i + 4)].join(' ');
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final digits = _digits;
    PaymentController.instance.addCard(
      SavedCard(
        id: 'card_${DateTime.now().millisecondsSinceEpoch}',
        brand: _brand,
        last4: digits.substring(digits.length - 4),
        holder: _holder.text.trim(),
        expiry: _expiry.text,
      ),
    );

    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Card added'), behavior: SnackBarBehavior.floating),
    );
  }

  InputDecoration _decoration(String hint, IconData icon) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: c),
        );

    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.textGrey),
      prefixIcon: Icon(icon, color: AppColors.textGrey, size: 20),
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(vertical: 16),
      enabledBorder: border(Colors.transparent),
      focusedBorder: border(AppColors.primary),
      errorBorder: border(AppColors.danger),
      focusedErrorBorder: border(AppColors.danger),
    );
  }

  Widget _labeled(String label, Widget field) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 14)),
          const SizedBox(height: 8),
          field,
        ],
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Card', style: TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: true,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              // Live card preview
              Container(
                height: 190,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.navy, Color(0xFF2A3F73)],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _brand.label,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Icon(Icons.contactless_outlined, color: Colors.white70),
                      ],
                    ),
                    Text(
                      _maskedNumber(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            _holder.text.trim().isEmpty
                                ? 'CARDHOLDER NAME'
                                : _holder.text.trim().toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white70, fontSize: 13),
                          ),
                        ),
                        Text(
                          _expiry.text.isEmpty ? 'MM/YY' : _expiry.text,
                          style: const TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              _labeled(
                'Card number',
                TextFormField(
                  controller: _number,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [_CardNumberFormatter()],
                  decoration: _decoration('1234 5678 9012 3456', Icons.credit_card_rounded),
                  onChanged: (_) => setState(() {}),
                  validator: (v) {
                    final d = (v ?? '').replaceAll(RegExp(r'\D'), '');
                    if (d.isEmpty) return 'Card number is required';
                    if (d.length < 13) return 'Card number is too short';
                    return _luhnValid(d) ? null : 'Invalid card number';
                  },
                ),
              ),
              const SizedBox(height: 18),
              _labeled(
                'Cardholder name',
                TextFormField(
                  controller: _holder,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: _decoration('Name on card', Icons.person_outline_rounded),
                  onChanged: (_) => setState(() {}),
                  validator: (v) =>
                      (v ?? '').trim().length < 3 ? 'Enter the name on the card' : null,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _labeled(
                      'Expiry date',
                      TextFormField(
                        controller: _expiry,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [_ExpiryFormatter()],
                        decoration: _decoration('MM/YY', Icons.calendar_today_outlined),
                        onChanged: (_) => setState(() {}),
                        validator: (v) {
                          final value = v ?? '';
                          if (value.length != 5) return 'Use MM/YY';
                          final month = int.tryParse(value.substring(0, 2)) ?? 0;
                          final year = int.tryParse(value.substring(3)) ?? 0;
                          if (month < 1 || month > 12) return 'Invalid month';
                          final endOfMonth = DateTime(2000 + year, month + 1, 1);
                          return endOfMonth.isAfter(DateTime.now()) ? null : 'Card expired';
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _labeled(
                      'CVV',
                      TextFormField(
                        controller: _cvv,
                        keyboardType: TextInputType.number,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        decoration: _decoration('123', Icons.lock_outline_rounded),
                        validator: (v) {
                          final len = (v ?? '').length;
                          final needed = _brand == CardBrand.amex ? 4 : 3;
                          return len == needed ? null : '$needed digits';
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              PrimaryButton(label: 'Save Card', onPressed: _save),
              const SizedBox(height: 12),
              const Text(
                'Your CVV and full card number are never saved.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textGrey, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Formats digits as "1234 5678 9012 3456" (max 16 digits).
class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 16) digits = digits.substring(0, 16);

    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Formats digits as "MM/YY".
class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 4) digits = digits.substring(0, 4);

    final text = digits.length >= 3
        ? '${digits.substring(0, 2)}/${digits.substring(2)}'
        : digits;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
