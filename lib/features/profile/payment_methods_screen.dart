import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../core/state/payment_controller.dart';
import '../../core/widgets/primary_button.dart';
import '../../data/models/payment_method.dart';

class PaymentMethodsScreen extends StatelessWidget {
  const PaymentMethodsScreen({super.key});

  PaymentController get _payments => PaymentController.instance;

  Future<void> _onOptionTap(BuildContext context, PaymentOption option) async {
    if (!option.needsAccount || _payments.linkedAccount(option.id) != null) {
      _payments.select(option.id);
      return;
    }
    await _link(context, option);
  }

  Future<void> _link(BuildContext context, PaymentOption option) async {
    final value = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _LinkAccountSheet(
        option: option,
        initial: _payments.linkedAccount(option.id),
      ),
    );
    if (value != null) _payments.linkAccount(option.id, value);
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String action,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action, style: const TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Widget _optionTile(BuildContext context, PaymentOption o) {
    final account = _payments.linkedAccount(o.id);
    final needsLink = o.needsAccount && account == null;

    return _MethodTile(
      icon: o.icon,
      title: o.title,
      subtitle: account != null ? 'Linked  •  $account' : o.subtitle,
      selected: _payments.selectedId == o.id,
      showLinkLabel: needsLink,
      onTap: () => _onOptionTap(context, o),
      actionIcon: account != null ? Icons.link_off_rounded : null,
      actionTooltip: 'Unlink account',
      onAction: account == null
          ? null
          : () async {
              final ok = await _confirm(
                context,
                title: 'Unlink ${o.title}?',
                message: 'You can link it again at any time.',
                action: 'Unlink',
              );
              if (ok) _payments.unlinkAccount(o.id);
            },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Methods', style: TextStyle(fontWeight: FontWeight.w800)),
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: _payments,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              const _SectionTitle('Credit / Debit cards'),
              for (final card in _payments.cards)
                _MethodTile(
                  icon: Icons.credit_card_rounded,
                  title: card.title,
                  subtitle: '${card.holder}  •  Expires ${card.expiry}',
                  selected: _payments.selectedId == card.id,
                  onTap: () => _payments.select(card.id),
                  actionIcon: Icons.delete_outline_rounded,
                  actionTooltip: 'Remove card',
                  onAction: () async {
                    final ok = await _confirm(
                      context,
                      title: 'Remove card?',
                      message: '${card.title} will be removed from your account.',
                      action: 'Remove',
                    );
                    if (ok) _payments.removeCard(card.id);
                  },
                ),
              _AddCardTile(onTap: () => Navigator.pushNamed(context, AppRoutes.addCard)),
              const SizedBox(height: 24),
              const _SectionTitle('Pakistan'),
              for (final o in PaymentCatalog.pakistan) _optionTile(context, o),
              const SizedBox(height: 24),
              const _SectionTitle('International'),
              for (final o in PaymentCatalog.international) _optionTile(context, o),
              const SizedBox(height: 20),
              const Text(
                'The method you select here is used when you confirm a booking. '
                'Full card numbers and CVV are never stored.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textGrey, fontSize: 12),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 10),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      );
}

class _MethodTile extends StatelessWidget {
  const _MethodTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.showLinkLabel = false,
    this.actionIcon,
    this.actionTooltip,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final bool showLinkLabel;
  final VoidCallback onTap;
  final IconData? actionIcon;
  final String? actionTooltip;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: selected ? const Color(0xFFFFF1EE) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: AppColors.navy),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
                      ),
                    ],
                  ),
                ),
                if (actionIcon != null)
                  IconButton(
                    onPressed: onAction,
                    tooltip: actionTooltip,
                    icon: Icon(actionIcon, color: AppColors.danger),
                    visualDensity: VisualDensity.compact,
                  ),
                if (showLinkLabel)
                  const Padding(
                    padding: EdgeInsets.only(left: 4, right: 4),
                    child: Text(
                      'Link',
                      style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
                    ),
                  )
                else
                  Icon(
                    selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                    color: selected ? AppColors.primary : AppColors.border,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddCardTile extends StatelessWidget {
  const _AddCardTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.primary),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_rounded, color: AppColors.primary),
            SizedBox(width: 6),
            Text(
              'Add new card',
              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet to link a wallet (mobile number) or PayPal (email).
class _LinkAccountSheet extends StatefulWidget {
  const _LinkAccountSheet({required this.option, this.initial});

  final PaymentOption option;
  final String? initial;

  @override
  State<_LinkAccountSheet> createState() => _LinkAccountSheetState();
}

class _LinkAccountSheetState extends State<_LinkAccountSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial ?? '');

  bool get _isMobile => widget.option.accountKind == AccountKind.mobile;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String? _validate(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return _isMobile ? 'Enter your mobile number' : 'Enter your email';

    if (_isMobile) {
      final cleaned = value.replaceAll(RegExp(r'[\s-]'), '');
      final ok = RegExp(r'^(?:\+92|92|0)?3\d{9}$').hasMatch(cleaned);
      return ok ? null : 'Enter a valid Pakistani mobile number';
    }
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
    return ok ? null : 'Enter a valid email';
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(context, _controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.option;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Link ${o.title}', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              _isMobile
                  ? 'Enter the mobile number registered with ${o.title}.'
                  : 'Enter the email address of your ${o.title} account.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _controller,
              autofocus: true,
              keyboardType: _isMobile ? TextInputType.phone : TextInputType.emailAddress,
              inputFormatters: _isMobile
                  ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9+ \-]'))]
                  : null,
              decoration: InputDecoration(
                hintText: _isMobile ? '0300 1234567' : 'name@example.com',
                prefixIcon: Icon(
                  _isMobile ? Icons.phone_outlined : Icons.mail_outline_rounded,
                  size: 20,
                ),
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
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
              validator: _validate,
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 20),
            PrimaryButton(label: 'Link account', onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
