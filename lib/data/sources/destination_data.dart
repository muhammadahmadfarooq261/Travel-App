import '../models/destination.dart';

/// Dummy data. Replace with API / Firebase calls later.
///
/// NOTE: addresses, distances and reviews below are SAMPLE content so the
/// screens look complete. Replace them with real information before release.
class DestinationData {
  DestinationData._();

  static const List<String> categories = ['All', 'Beach', 'Mountain', 'City', 'Resort'];

  static const List<String> _commonRules = [
    'No smoking inside the rooms',
    'No parties or events',
    'Quiet hours from 10:00 PM to 7:00 AM',
    'Valid photo ID required at check-in',
  ];

  static const String _flexible =
      'Free cancellation up to 48 hours before check-in. After that, the first night '
      'is charged. No-shows are charged in full.';

  static const List<Destination> all = [
    Destination(
      id: '1',
      name: 'Bali Sunset Villa',
      location: 'Bali, Indonesia',
      category: 'Resort',
      imageUrl: 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=900',
      pricePerNight: 120,
      rating: 4.5,
      reviewCount: 248,
      guests: 4,
      bedrooms: 2,
      bathrooms: 2,
      description:
          'Wake up to warm sunshine and finish every day with a glowing sunset over the '
          'rice fields. This private villa has a traditional Balinese roof, a shaded '
          'terrace and its own swimming pool, so you can relax in complete privacy.\n\n'
          'Both bedrooms are air-conditioned with comfortable beds and fresh linen. '
          'The open living area flows onto a garden with sun loungers, and a daily '
          'breakfast is served at your door. The beach and the local cafes are only a '
          'short ride away, and our team can arrange scooters, tours and massages.',
      amenities: [
        Amenity.wifi,
        Amenity.pool,
        Amenity.breakfast,
        Amenity.airConditioning,
        Amenity.parking,
        Amenity.kitchen,
        Amenity.tv,
        Amenity.airportShuttle,
      ],
      address: 'Seminyak Beach Road, Seminyak, Bali, Indonesia',
      nearby: [
        NearbyPlace('Seminyak Beach', '1.2 km', NearbyKind.beach),
        NearbyPlace('Local cafes and restaurants', '600 m', NearbyKind.food),
        NearbyPlace('Seminyak Square', '2.5 km', NearbyKind.shopping),
        NearbyPlace('Ngurah Rai Airport', '14 km', NearbyKind.airport),
      ],
      checkInTime: '2:00 PM',
      checkOutTime: '12:00 PM',
      rules: _commonRules,
      cancellationPolicy: _flexible,
      reviews: [
        Review(
          author: 'Sara M.',
          rating: 5,
          comment: 'Beautiful villa and a very helpful team. The private pool was perfect.',
          date: 'October 2026',
        ),
        Review(
          author: 'Daniel K.',
          rating: 4.5,
          comment: 'Quiet, clean and close to everything. Breakfast was delicious.',
          date: 'September 2026',
        ),
        Review(
          author: 'Hira A.',
          rating: 4,
          comment: 'Great value for the price. The airport pickup was smooth.',
          date: 'August 2026',
        ),
      ],
    ),
    Destination(
      id: '2',
      name: 'Blue Lagoon Beach',
      location: 'Maldives',
      category: 'Beach',
      imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=900',
      pricePerNight: 150,
      rating: 4.6,
      reviewCount: 312,
      guests: 3,
      bedrooms: 1,
      bathrooms: 1,
      description:
          'Step out of your room and straight onto soft white sand. Blue Lagoon Beach '
          'sits beside crystal-clear shallow water, ideal for swimming and snorkelling '
          'right from the shore.\n\n'
          'The bright, air-conditioned room has a sea-facing balcony, and breakfast is '
          'served on the beach each morning. Guests can borrow snorkel gear and kayaks '
          'for free, and boat trips to nearby reefs leave every day.',
      amenities: [
        Amenity.wifi,
        Amenity.breakfast,
        Amenity.beachAccess,
        Amenity.airConditioning,
        Amenity.restaurant,
        Amenity.airportShuttle,
      ],
      address: 'North Malé Atoll, Maldives',
      nearby: [
        NearbyPlace('Private beach', 'On site', NearbyKind.beach),
        NearbyPlace('House reef (snorkelling)', '100 m', NearbyKind.attraction),
        NearbyPlace('Resort restaurant', '50 m', NearbyKind.food),
        NearbyPlace('Velana Airport (speedboat)', '35 min', NearbyKind.airport),
      ],
      checkInTime: '2:00 PM',
      checkOutTime: '11:00 AM',
      rules: _commonRules,
      cancellationPolicy: _flexible,
      reviews: [
        Review(
          author: 'Omar R.',
          rating: 5,
          comment: 'The water is unreal. We snorkelled every day and loved it.',
          date: 'November 2026',
        ),
        Review(
          author: 'Emily T.',
          rating: 4.5,
          comment: 'Peaceful and friendly staff. Breakfast on the beach was a highlight.',
          date: 'October 2026',
        ),
        Review(
          author: 'Zain H.',
          rating: 4,
          comment: 'Beautiful place. Transfers take a while, so plan your arrival time.',
          date: 'July 2026',
        ),
      ],
    ),
    Destination(
      id: '3',
      name: 'Alpine Mountain Lodge',
      location: 'Swiss Alps, Switzerland',
      category: 'Mountain',
      imageUrl: 'https://images.unsplash.com/photo-1464822759023-fed622ff2c3b?w=900',
      pricePerNight: 130,
      rating: 4.4,
      reviewCount: 176,
      guests: 4,
      bedrooms: 2,
      bathrooms: 1,
      description:
          'A warm wooden lodge surrounded by snowy peaks and quiet pine forest. It is '
          'the perfect base for skiing in winter and hiking in summer, with trails '
          'starting right at the door.\n\n'
          'Inside you will find a stone fireplace, soft blankets and large windows with '
          'mountain views. A hearty breakfast is included, and the lodge shuttle takes '
          'guests to the nearest cable car every morning.',
      amenities: [
        Amenity.wifi,
        Amenity.parking,
        Amenity.kitchen,
        Amenity.tv,
        Amenity.spa,
        Amenity.breakfast,
      ],
      address: 'Alpenstrasse, Swiss Alps, Switzerland',
      nearby: [
        NearbyPlace('Cable car station', '1.5 km', NearbyKind.transport),
        NearbyPlace('Hiking trails', 'At the door', NearbyKind.attraction),
        NearbyPlace('Village market and cafes', '2 km', NearbyKind.food),
        NearbyPlace('Train station', '6 km', NearbyKind.transport),
      ],
      checkInTime: '3:00 PM',
      checkOutTime: '11:00 AM',
      rules: _commonRules,
      cancellationPolicy: _flexible,
      reviews: [
        Review(
          author: 'Lukas W.',
          rating: 4.5,
          comment: 'Cosy lodge with an amazing view. The fireplace made the evenings.',
          date: 'December 2025',
        ),
        Review(
          author: 'Ayesha N.',
          rating: 4,
          comment: 'Great hiking nearby and a lovely host. A little cold at night.',
          date: 'August 2026',
        ),
        Review(
          author: 'Marco B.',
          rating: 4.5,
          comment: 'Very clean and quiet. The shuttle to the cable car is very handy.',
          date: 'February 2026',
        ),
      ],
    ),
    Destination(
      id: '4',
      name: 'Downtown City Stay',
      location: 'New York, USA',
      category: 'City',
      imageUrl: 'https://images.unsplash.com/photo-1480714378408-67cf0d13bc1b?w=900',
      pricePerNight: 110,
      rating: 4.3,
      reviewCount: 521,
      guests: 2,
      bedrooms: 1,
      bathrooms: 1,
      description:
          'A modern apartment in the middle of the city, with restaurants, shops and '
          'subway stations just outside the door. Large windows fill the room with '
          'light and give you a view of the skyline.\n\n'
          'The space is built for both work and rest: fast Wi-Fi, a desk, a comfortable '
          'bed and a small kitchen. Breakfast cafes are a minute away, and the '
          'self check-in makes late arrivals easy.',
      amenities: [
        Amenity.wifi,
        Amenity.airConditioning,
        Amenity.kitchen,
        Amenity.tv,
        Amenity.gym,
        Amenity.breakfast,
      ],
      address: 'Downtown, Manhattan, New York, USA',
      nearby: [
        NearbyPlace('Subway station', '300 m', NearbyKind.transport),
        NearbyPlace('Cafes and restaurants', '100 m', NearbyKind.food),
        NearbyPlace('Shopping district', '1 km', NearbyKind.shopping),
        NearbyPlace('Central Park', '3 km', NearbyKind.attraction),
        NearbyPlace('JFK Airport', '25 km', NearbyKind.airport),
      ],
      checkInTime: '3:00 PM',
      checkOutTime: '11:00 AM',
      rules: _commonRules,
      cancellationPolicy: _flexible,
      reviews: [
        Review(
          author: 'Jessica P.',
          rating: 4.5,
          comment: 'Perfect location and a very comfortable bed. Easy self check-in.',
          date: 'November 2026',
        ),
        Review(
          author: 'Hamza S.',
          rating: 4,
          comment: 'Small but clean and well equipped. A bit noisy at night, as expected.',
          date: 'October 2026',
        ),
        Review(
          author: 'Anna L.',
          rating: 4.5,
          comment: 'Loved the view and being able to walk everywhere.',
          date: 'June 2026',
        ),
      ],
    ),
    Destination(
      id: '5',
      name: 'Cliffside Resort',
      location: 'Santorini, Greece',
      category: 'Resort',
      imageUrl: 'https://images.unsplash.com/photo-1582719508461-905c673771fd?w=900',
      pricePerNight: 180,
      rating: 4.7,
      reviewCount: 389,
      guests: 4,
      bedrooms: 2,
      bathrooms: 2,
      description:
          'Perched on the cliff edge with a sweeping view of the sea, Cliffside Resort '
          'has one of the best sunset spots on the island. Relax by the infinity pool, '
          'lie back on a sun lounger and watch the light change over the water.\n\n'
          'Rooms are bright and airy with private balconies, and the on-site restaurant '
          'serves fresh seafood and local wine. The spa offers massages and treatments, '
          'and the team can plan boat tours, wine tastings and airport transfers.',
      amenities: [
        Amenity.wifi,
        Amenity.pool,
        Amenity.breakfast,
        Amenity.spa,
        Amenity.restaurant,
        Amenity.airConditioning,
        Amenity.parking,
        Amenity.airportShuttle,
      ],
      address: 'Oia Caldera Road, Santorini, Greece',
      nearby: [
        NearbyPlace('Sunset viewpoint', '300 m', NearbyKind.attraction),
        NearbyPlace('Oia village centre', '800 m', NearbyKind.shopping),
        NearbyPlace('Amoudi Bay restaurants', '1.5 km', NearbyKind.food),
        NearbyPlace('Santorini Airport', '20 km', NearbyKind.airport),
      ],
      checkInTime: '2:00 PM',
      checkOutTime: '11:00 AM',
      rules: _commonRules,
      cancellationPolicy: _flexible,
      reviews: [
        Review(
          author: 'Nadia F.',
          rating: 5,
          comment: 'The sunset from the pool is something I will never forget.',
          date: 'October 2026',
        ),
        Review(
          author: 'George D.',
          rating: 5,
          comment: 'Excellent service and food. The staff arranged everything for us.',
          date: 'September 2026',
        ),
        Review(
          author: 'Bilal Q.',
          rating: 4,
          comment: 'Stunning views. There are many steps, so pack light.',
          date: 'May 2026',
        ),
      ],
    ),
    Destination(
      id: '6',
      name: 'Tropical Bay',
      location: 'Phuket, Thailand',
      category: 'Beach',
      imageUrl: 'https://images.unsplash.com/photo-1519046904884-53103b34b206?w=900',
      pricePerNight: 95,
      rating: 4.2,
      reviewCount: 204,
      guests: 3,
      bedrooms: 1,
      bathrooms: 1,
      description:
          'A relaxed hideaway on a quiet bay with calm turquoise water and palm trees. '
          'It is a great choice for families and couples who want an easy beach holiday '
          'without the crowds.\n\n'
          'Rooms are simple, clean and a short walk from the sand. There is a pool for '
          'lazy afternoons, and the night market and Thai restaurants nearby let you '
          'try great local food at friendly prices.',
      amenities: [
        Amenity.pool,
        Amenity.wifi,
        Amenity.airConditioning,
        Amenity.beachAccess,
        Amenity.parking,
        Amenity.breakfast,
      ],
      address: 'Kata Noi Bay, Phuket, Thailand',
      nearby: [
        NearbyPlace('Bay beach', '150 m', NearbyKind.beach),
        NearbyPlace('Night market', '1.8 km', NearbyKind.shopping),
        NearbyPlace('Thai street food', '300 m', NearbyKind.food),
        NearbyPlace('Phuket Airport', '45 km', NearbyKind.airport),
      ],
      checkInTime: '2:00 PM',
      checkOutTime: '12:00 PM',
      rules: _commonRules,
      cancellationPolicy: _flexible,
      reviews: [
        Review(
          author: 'Sana I.',
          rating: 4.5,
          comment: 'Calm beach and kind staff. Perfect for a family trip.',
          date: 'November 2026',
        ),
        Review(
          author: 'Tom H.',
          rating: 4,
          comment: 'Good value. Rooms are simple but clean and the pool is great.',
          date: 'September 2026',
        ),
        Review(
          author: 'Maria C.',
          rating: 4,
          comment: 'Loved the street food nearby. A scooter makes getting around easy.',
          date: 'March 2026',
        ),
      ],
    ),
  ];

  static List<Destination> topRated() {
    final list = [...all]..sort((a, b) => b.rating.compareTo(a.rating));
    return list;
  }
}