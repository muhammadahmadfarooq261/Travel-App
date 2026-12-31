import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/profile_controller.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/sources/support_service.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen> {
  static const List<String> _topics = ['Booking', 'Payment', 'Account', 'Other'];

  static const List<(String, String)> _faqs = [
    (
      'How do I book a stay?',
      'Open a destination from Home or Explore and tap Book Now. On the Trips tab '
          'choose your check-in and check-out dates, pick a payment method, then tap '
          'Confirm Booking.',
    ),
    (
      'How do I change my dates?',
      'Before confirming, tap the Check-in or Check-out box on the Trips tab. '
          'After a booking is confirmed, cancel it from Profile > My trips and book again '
          'with the new dates.',
    ),
    (
      'How do I cancel a booking?',
      'Go to Profile > My trips > Upcoming and tap Cancel booking. A booking can be '
          'cancelled until its check-in date.',
    ),
    (
      'Which payment methods can I use?',
      'In Pakistan: JazzCash, Easypaisa, bank transfer and pay at hotel. '
          'International: PayPal, Apple Pay and Google Pay. Credit and debit cards '
          '(Visa, Mastercard, Amex, UnionPay) work everywhere. Manage them in '
          'Profile > Payment methods.',
    ),
    (
      'Is my card information safe?',
      'Only the last four digits, the name and the expiry date of a saved card are kept. '
          'The full card number and the CVV are never stored.',
    ),
    (
      'How do I save a place for later?',
      'Tap the heart on any destination. Your saved places are listed in '
          'Profile > Favorites.',
    ),
    (
      'How do I change my profile photo?',
      'Go to Profile > Edit profile and tap your photo. You can choose a picture from '
          'your gallery, remove it, or pick an avatar colour.',
    ),
  ];

  final _formKey = GlobalKey<FormState>();
  final _message = TextEditingController();

  String _topic = _topics.first;
  bool _sending = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _copy(String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$label copied'), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final email = ProfileController.instance.profile.email;
    setState(() => _sending = true);
    try {
      await SupportService.submit(topic: _topic, message: _message.text.trim(), email: email);
      if (!mounted) return;
      _message.clear();
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          icon: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 48),
          title: const Text('Message sent'),
          content: Text(
            'Thanks for contacting us. We will reply to $email as soon as possible.',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
          ],
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not send your message. Please try again.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleMedium;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support', style: TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: true,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        behavior: HitTestBehavior.translucent,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            // Contact
            Text('Contact us', style: titleStyle),
            const SizedBox(height: 4),
            const Text(
              'Tap to copy',
              style: TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
            const SizedBox(height: 10),
            _ContactTile(
              icon: Icons.mail_outline_rounded,
              title: 'Email',
              value: AppStrings.supportEmail,
              onTap: () => _copy('Email', AppStrings.supportEmail),
            ),
            _ContactTile(
              icon: Icons.phone_outlined,
              title: 'Phone / WhatsApp',
              value: AppStrings.supportPhone,
              onTap: () => _copy('Phone number', AppStrings.supportPhone),
            ),
            _ContactTile(
              icon: Icons.schedule_rounded,
              title: 'Support hours',
              value: AppStrings.supportHours,
            ),
            const SizedBox(height: 24),

            // FAQ
            Text('Frequently asked questions', style: titleStyle),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var i = 0; i < _faqs.length; i++) ...[
                    Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        iconColor: AppColors.primary,
                        title: Text(
                          _faqs[i].$1,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.navy,
                            fontSize: 14,
                          ),
                        ),
                        children: [
                          Text(_faqs[i].$2, style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                    ),
                    if (i < _faqs.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Message form
            Text('Send us a message', style: titleStyle),
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: _topics.map((t) {
                      final selected = t == _topic;
                      return ChoiceChip(
                        label: Text(t),
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: AppColors.navy,
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        labelStyle: TextStyle(color: selected ? Colors.white : AppColors.navy),
                        onSelected: (_) => setState(() => _topic = t),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _message,
                    minLines: 4,
                    maxLines: 6,
                    maxLength: 500,
                    textInputAction: TextInputAction.newline,
                    decoration: InputDecoration(
                      hintText: 'Describe your problem or question...',
                      hintStyle: const TextStyle(color: AppColors.textGrey),
                      filled: true,
                      fillColor: AppColors.surface,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.primary),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.danger),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.danger),
                      ),
                    ),
                    validator: (v) => (v ?? '').trim().length < 10
                        ? 'Please write at least 10 characters'
                        : null,
                  ),
                  const SizedBox(height: 8),
                  PrimaryButton(
                    label: _sending ? 'Sending...' : 'Send message',
                    onPressed: _sending ? null : _send,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.title,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(icon, color: AppColors.navy),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        value,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onTap != null)
                  const Icon(Icons.copy_rounded, size: 18, color: AppColors.textGrey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
