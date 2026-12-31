import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../core/state/bookings_controller.dart';
import '../../core/state/nav_controller.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/animations.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/models/booking.dart';

/// Profile > My trips: all bookings, split into Upcoming and Past.
class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: BookingsController.instance,
      builder: (context, _) {
        final today = DateUtils.dateOnly(DateTime.now());
        final all = BookingsController.instance.bookings;
        final upcoming = all.where((b) => b.checkOut.isAfter(today)).toList();
        final past = all.where((b) => !b.checkOut.isAfter(today)).toList();

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('My Trips', style: TextStyle(fontWeight: FontWeight.w800)),
              centerTitle: true,
              bottom: TabBar(
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textGrey,
                indicatorColor: AppColors.primary,
                tabs: [
                  Tab(text: 'Upcoming (${upcoming.length})'),
                  Tab(text: 'Past (${past.length})'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _BookingList(items: upcoming, isUpcoming: true, today: today),
                _BookingList(items: past, isUpcoming: false, today: today),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BookingList extends StatelessWidget {
  const _BookingList({required this.items, required this.isUpcoming, required this.today});

  final List<Booking> items;
  final bool isUpcoming;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.luggage_outlined,
        title: isUpcoming ? 'No upcoming trips' : 'No past trips',
        subtitle: isUpcoming
            ? 'Your confirmed bookings will appear here.'
            : 'Trips you have completed will appear here.',
        actionLabel: isUpcoming ? 'Explore destinations' : null,
        onAction: isUpcoming
            ? () {
                Navigator.of(context).popUntil((route) => route.isFirst);
                NavController.openExplore();
              }
            : null,
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, i) => FadeSlideIn(
        key: ValueKey(items[i].id),
        index: i,
        child: _BookingCard(booking: items[i], isUpcoming: isUpcoming, today: today),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({required this.booking, required this.isUpcoming, required this.today});

  final Booking booking;
  final bool isUpcoming;
  final DateTime today;

  bool get _canCancel => isUpcoming && booking.checkIn.isAfter(today);

  (String, Color, Color) get _status {
    if (!isUpcoming) return ('Completed', const Color(0xFFEDEDED), AppColors.textGrey);
    if (!booking.checkIn.isAfter(today)) {
      return ('Ongoing', const Color(0xFFE5F1FB), const Color(0xFF0B6BCB));
    }
    return ('Confirmed', const Color(0xFFE6F6EE), AppColors.success);
  }

  Future<void> _cancel(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel booking?'),
        content: Text(
          'Your stay at ${booking.destination.name} '
          '(${Formatters.dateRange(booking.checkIn, booking.checkOut)}) will be cancelled.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep booking')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Cancel booking', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    BookingsController.instance.remove(booking.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Booking cancelled'), behavior: SnackBarBehavior.floating),
      );
  }

  @override
  Widget build(BuildContext context) {
    final d = booking.destination;
    final (statusText, statusBg, statusFg) = _status;

    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, AppRoutes.detail, arguments: d),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, 3)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(width: 80, height: 80, child: AppNetworkImage(url: d.imageUrl, width: 250)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              d.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: statusBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              statusText,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: statusFg,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(d.location,
                          style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
                      const SizedBox(height: 8),
                      Text(
                        Formatters.dateRange(booking.checkIn, booking.checkOut),
                        style: const TextStyle(fontSize: 13, color: AppColors.navy),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _InfoLine(label: 'Booking ref', value: booking.reference),
            if (booking.paymentLabel.isNotEmpty)
              _InfoLine(label: 'Payment', value: booking.paymentLabel),
            _InfoLine(
              label: '${booking.nights} ${booking.nights == 1 ? 'night' : 'nights'}',
              value: Formatters.money(booking.total, decimals: 2),
              bold: true,
            ),
            if (_canCancel)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _cancel(context),
                  child: const Text('Cancel booking', style: TextStyle(color: AppColors.danger)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value, this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textGrey)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: bold ? 15 : 13,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                color: AppColors.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
