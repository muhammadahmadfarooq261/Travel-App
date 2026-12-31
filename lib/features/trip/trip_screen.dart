import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/routes/app_routes.dart';
import '../../core/state/bookings_controller.dart';
import '../../core/state/payment_controller.dart';
import '../../core/state/trip_controller.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/animations.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/rating_row.dart';
import '../../data/models/booking.dart';

/// "My Trip" tab: selected stay, check-in / check-out dates and price summary.
class TripScreen extends StatelessWidget {
  const TripScreen({super.key});

  TripController get _trip => TripController.instance;

  Future<void> _pickCheckIn(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _trip.checkIn,
      firstDate: _trip.today,
      lastDate: _trip.today.add(const Duration(days: 365)),
      helpText: 'Select check-in date',
    );
    if (picked != null) _trip.setCheckIn(picked);
  }

  Future<void> _pickCheckOut(BuildContext context) async {
    final firstDate = _trip.checkIn.add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: _trip.checkOut.isBefore(firstDate) ? firstDate : _trip.checkOut,
      firstDate: firstDate,
      lastDate: _trip.today.add(const Duration(days: 730)),
      helpText: 'Select check-out date',
    );
    if (picked != null) _trip.setCheckOut(picked);
  }

  Future<void> _confirm(BuildContext context) async {
    final booking = Booking(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      destination: _trip.destination,
      checkIn: _trip.checkIn,
      checkOut: _trip.checkOut,
      nights: _trip.nights,
      total: _trip.total,
      paymentLabel: PaymentController.instance.selectedDescription,
    );
    BookingsController.instance.add(booking);

    final viewTrips = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 600),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 48),
        ),
        title: const Text('Booking confirmed'),
        content: Text(
          '${booking.destination.name}\n'
          '${Formatters.dateRange(booking.checkIn, booking.checkOut)}\n'
          '${booking.nights} ${booking.nights == 1 ? 'night' : 'nights'}  \u2022  '
          '${Formatters.money(booking.total, decimals: 2)}\n'
          'Payment: ${booking.paymentLabel}\n'
          'Ref: ${booking.reference}',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Done')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('View my trips'),
          ),
        ],
      ),
    );

    if (viewTrips == true && context.mounted) {
      Navigator.pushNamed(context, AppRoutes.myBookings);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: _trip,
        builder: (context, _) {
          final d = _trip.destination;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Text(AppStrings.myTrip, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 16),

              // Trip card
              FadeSlideIn(
                child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, 3)),
                  ],
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        width: 78,
                        height: 78,
                        child: AppNetworkImage(url: d.imageUrl, width: 250),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            d.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          RatingRow(rating: d.rating, size: 14),
                          const SizedBox(height: 12),
                          Text(
                            '${Formatters.money(d.pricePerNight)}/night',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              ),
              const Divider(height: 36),

              // Dates
              FadeSlideIn(
                index: 1,
                child: Row(
                children: [
                  Expanded(
                    child: _DateField(
                      label: 'Check-in',
                      value: Formatters.date(_trip.checkIn),
                      onTap: () => _pickCheckIn(context),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _DateField(
                      label: 'Check-out',
                      value: Formatters.date(_trip.checkOut),
                      onTap: () => _pickCheckOut(context),
                    ),
                  ),
                ],
              ),
              ),
              const Divider(height: 36),

              // Price
              FadeSlideIn(index: 2, child: Text('Price', style: Theme.of(context).textTheme.titleMedium)),
              const SizedBox(height: 10),
              _PriceRow(label: 'Subtotal (${_trip.nights} nights)', value: _trip.subtotal),
              _PriceRow(label: 'Discount', value: -_trip.discount),
              _PriceRow(label: 'Tax', value: _trip.tax),
              const Divider(height: 24),
              _PriceRow(label: 'Total Price', value: _trip.total, bold: true),
              const Divider(height: 36),

              // Payment method
              Text('Payment method', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              ListenableBuilder(
                listenable: PaymentController.instance,
                builder: (context, _) => _PaymentRow(
                  label: PaymentController.instance.selectedDescription,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.paymentMethods),
                ),
              ),
              const SizedBox(height: 28),
              FadeSlideIn(
                index: 4,
                child: PrimaryButton(label: 'Confirm Booking', onPressed: () => _confirm(context)),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.value, required this.onTap});

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: OutlinedButton(
            onPressed: onTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.navy,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              side: const BorderSide(color: AppColors.border),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          ),
        ),
      ],
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.label, required this.value, this.bold = false});

  final String label;
  final double value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: bold ? 18 : 14,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w400,
      color: AppColors.navy,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          AnimatedMoney(value: value, style: style),
        ],
      ),
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            const Icon(Icons.credit_card_rounded, color: AppColors.navy, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.navy,
                ),
              ),
            ),
            const Text(
              'Change',
              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}
