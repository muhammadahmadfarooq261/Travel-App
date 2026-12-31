import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';

/// Privacy policy.
///
/// NOTE: this is a general template written for a travel-booking app.
/// Adjust it to what your app really does and have it reviewed
/// (ideally by a lawyer) before you publish the app.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const String _lastUpdated = '30 November 2026';

  static const List<(String, String)> _sections = [
    (
      'Introduction',
      'Easy Travel ("we", "our") helps you discover places to stay and book them. '
          'This policy explains what information we collect, how we use it and the choices '
          'you have. By using the app you agree to this policy.',
    ),
    (
      'Information we collect',
      'Account details: your name, email address, phone number, location and date of birth, '
          'and the profile photo you choose.\n\n'
          'Booking details: the places you book, your dates and your booking history.\n\n'
          'Saved items: your favourite destinations and your preferred payment method.\n\n'
          'Support messages: what you write to us when you contact support.',
    ),
    (
      'How we use your information',
      'To create and manage your account, to process and show your bookings, to provide '
          'customer support, to improve the app, and to send booking updates if you have '
          'turned on notifications.',
    ),
    (
      'Payment information',
      'Payments are handled by the payment provider you choose. We keep only the last four '
          'digits, the cardholder name and the expiry date of a saved card. We never store '
          'your full card number or your CVV.',
    ),
    (
      'Sharing your information',
      'We share the details needed to complete a booking (for example your name and dates) '
          'with the hotel or host. We share payment details with the payment provider. '
          'We may also share information when the law requires it. We do not sell your '
          'personal information.',
    ),
    (
      'Photos and permissions',
      'The app asks for access to your photo gallery only when you choose to set a profile '
          'photo. You can remove the photo at any time from Edit profile.',
    ),
    (
      'Data security',
      'We use reasonable technical and organisational measures to protect your information. '
          'No method of storage or transfer is completely secure, so we cannot guarantee '
          'absolute security.',
    ),
    (
      'How long we keep data',
      'We keep your information while your account is active and for as long as needed to '
          'meet legal, accounting and dispute requirements.',
    ),
    (
      'Your choices',
      'You can view and update your details in Profile > Edit profile, cancel upcoming '
          'bookings in Profile > My trips, remove saved cards in Profile > Payment methods, '
          'and switch notifications on or off in Profile. To ask for a copy of your data or '
          'to delete your account, contact us.',
    ),
    (
      'Children',
      'The app is not meant for children under 13, and we do not knowingly collect '
          'information from them.',
    ),
    (
      'Changes to this policy',
      'We may update this policy from time to time. The "last updated" date at the top '
          'shows when it last changed.',
    ),
    (
      'Contact us',
      'Questions about this policy? Email us at ${AppStrings.supportEmail} or call '
          '${AppStrings.supportPhone} (${AppStrings.supportHours}).',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy', style: TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(Icons.shield_outlined, color: AppColors.navy),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Last updated: $_lastUpdated',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < _sections.length; i++) ...[
            Text('${i + 1}. ${_sections[i].$1}', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              _sections[i].$2,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
            const SizedBox(height: 20),
          ],
        ],
      ),
    );
  }
}
