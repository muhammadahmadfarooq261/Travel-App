import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/state/nav_controller.dart';
import '../../core/state/trip_controller.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/animations.dart';
import '../../core/widgets/app_network_image.dart';
import '../../core/widgets/favorite_button.dart';
import '../../core/widgets/primary_button.dart';
import '../../core/widgets/rating_row.dart';
import '../../data/models/destination.dart';

class DestinationDetailScreen extends StatefulWidget {
  const DestinationDetailScreen({super.key, required this.destination});

  final Destination destination;

  @override
  State<DestinationDetailScreen> createState() => _DestinationDetailScreenState();
}

class _DestinationDetailScreenState extends State<DestinationDetailScreen> {
  bool _expanded = false;

  Destination get d => widget.destination;

  IconData _amenityIcon(Amenity a) => switch (a) {
        Amenity.wifi => Icons.wifi_rounded,
        Amenity.pool => Icons.pool_rounded,
        Amenity.breakfast => Icons.free_breakfast_outlined,
        Amenity.parking => Icons.local_parking_rounded,
        Amenity.airConditioning => Icons.ac_unit_rounded,
        Amenity.spa => Icons.spa_outlined,
        Amenity.gym => Icons.fitness_center_rounded,
        Amenity.restaurant => Icons.restaurant_rounded,
        Amenity.beachAccess => Icons.beach_access_rounded,
        Amenity.kitchen => Icons.kitchen_rounded,
        Amenity.tv => Icons.tv_rounded,
        Amenity.airportShuttle => Icons.airport_shuttle_rounded,
      };

  IconData _nearbyIcon(NearbyKind k) => switch (k) {
        NearbyKind.airport => Icons.flight_rounded,
        NearbyKind.beach => Icons.beach_access_rounded,
        NearbyKind.food => Icons.restaurant_rounded,
        NearbyKind.shopping => Icons.shopping_bag_outlined,
        NearbyKind.attraction => Icons.photo_camera_outlined,
        NearbyKind.transport => Icons.directions_transit_rounded,
      };

  Future<void> _copyAddress() async {
    await Clipboard.setData(ClipboardData(text: d.address));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Address copied'), behavior: SnackBarBehavior.floating),
      );
  }

  void _book() {
    TripController.instance.selectDestination(d);
    Navigator.of(context).popUntil((route) => route.isFirst);
    NavController.tabIndex.value = NavController.trips;
  }

  // ---------- small building blocks ----------

  int _secIndex = 0;

  Widget _section(String title, Widget child) {
    return FadeSlideIn(
      index: 2 + _secIndex++,
      child: Padding(
        padding: const EdgeInsets.only(top: 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.navy, size: 22),
            const SizedBox(height: 6),
            Text(
              text,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.navy),
            ),
          ],
        ),
      ),
    );
  }

  Widget _description() {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.55);
    final long = d.description.length > 170;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child: Text(
            d.description,
            style: style,
            maxLines: _expanded || !long ? null : 4,
            overflow: _expanded || !long ? TextOverflow.visible : TextOverflow.ellipsis,
          ),
        ),
        if (long)
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                _expanded ? 'Read less' : 'Read more',
                style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700),
              ),
            ),
          ),
      ],
    );
  }

  Widget _facilities() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: d.amenities
          .map(
            (a) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(_amenityIcon(a), size: 18, color: AppColors.navy),
                  const SizedBox(width: 8),
                  Text(
                    a.label,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _locationCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1EE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.location_on_rounded, color: AppColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(d.location, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(d.address, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _copyAddress,
              icon: const Icon(Icons.copy_rounded, size: 16),
              label: const Text('Copy address'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 32),
              ),
            ),
          ),
          if (d.nearby.isNotEmpty) ...[
            const Divider(height: 22),
            Text('What is nearby', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            for (final n in d.nearby)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Icon(_nearbyIcon(n.kind), size: 18, color: AppColors.textGrey),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        n.name,
                        style: const TextStyle(fontSize: 14, color: AppColors.navy),
                      ),
                    ),
                    Text(
                      n.distance,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _timeBox(String label, String time, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: AppColors.navy),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textGrey)),
            const SizedBox(height: 2),
            Text(time, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    );
  }

  Widget _bullets(List<String> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final r in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.check_circle_outline_rounded, size: 17, color: AppColors.success),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(r, style: Theme.of(context).textTheme.bodyMedium)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _reviews() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              d.rating.toString(),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 34),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RatingRow(rating: d.rating, size: 17),
                const SizedBox(height: 2),
                Text('${d.reviewCount} reviews', style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (final r in d.reviews)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: AppColors.navy,
                      child: Text(
                        r.author[0],
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.author, style: Theme.of(context).textTheme.titleMedium),
                          Text(r.date, style: const TextStyle(fontSize: 11, color: AppColors.textGrey)),
                        ],
                      ),
                    ),
                    const Icon(Icons.star_rounded, size: 16, color: AppColors.star),
                    const SizedBox(width: 2),
                    Text(
                      r.rating.toString(),
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.navy),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(r.comment, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.45)),
              ],
            ),
          ),
      ],
    );
  }

  // ---------- screen ----------

  Widget _content() {
    _secIndex = 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(d.name, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Row(
          children: [
            const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textGrey),
            const SizedBox(width: 4),
            Flexible(
              child: Text(d.location, style: Theme.of(context).textTheme.bodyMedium),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            RatingRow(rating: d.rating),
            const SizedBox(width: 8),
            Text('(${d.reviewCount} reviews)', style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            _infoChip(Icons.people_outline_rounded, '${d.guests} guests'),
            const SizedBox(width: 10),
            _infoChip(Icons.bed_outlined, '${d.bedrooms} bedroom${d.bedrooms == 1 ? '' : 's'}'),
            const SizedBox(width: 10),
            _infoChip(Icons.bathtub_outlined, '${d.bathrooms} bath${d.bathrooms == 1 ? '' : 's'}'),
          ],
        ),
        _section('About this place', _description()),
        if (d.amenities.isNotEmpty) _section('Facilities', _facilities()),
        if (d.address.isNotEmpty) _section('Location', _locationCard()),
        _section(
          'Check-in & check-out',
          Row(
            children: [
              _timeBox('Check-in from', d.checkInTime, Icons.login_rounded),
              const SizedBox(width: 12),
              _timeBox('Check-out by', d.checkOutTime, Icons.logout_rounded),
            ],
          ),
        ),
        if (d.rules.isNotEmpty) _section('House rules', _bullets(d.rules)),
        if (d.cancellationPolicy.isNotEmpty)
          _section(
            'Cancellation policy',
            Text(
              d.cancellationPolicy,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ),
        if (d.reviews.isNotEmpty) _section('Guest reviews', _reviews()),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // A plain ListView (same widget the Trips and Profile tabs use):
      // photo on top, white rounded panel with all details below it.
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 320,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRect(child: ZoomIn(child: AppNetworkImage(url: d.imageUrl, width: 900))),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              size: 18,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        FavoriteButton(destinationId: d.id, withBackground: true),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Panel is pulled up 28 px so its rounded corners overlap the photo.
          Transform.translate(
            offset: const Offset(0, -28),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: _content(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(20, 12, 20, MediaQuery.of(context).padding.bottom + 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${Formatters.money(d.pricePerNight)}/night',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const Text('Taxes extra', style: TextStyle(fontSize: 11, color: AppColors.textGrey)),
              ],
            ),
            const Spacer(),
            PrimaryButton(label: AppStrings.bookNow, expand: false, onPressed: _book),
          ],
        ),
      ),
    );
  }
}
