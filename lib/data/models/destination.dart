class Destination {
  const Destination({
    required this.id,
    required this.name,
    required this.location,
    required this.category,
    required this.imageUrl,
    required this.pricePerNight,
    required this.rating,
    required this.description,
    this.amenities = const [],
    this.reviewCount = 0,
    this.guests = 2,
    this.bedrooms = 1,
    this.bathrooms = 1,
    this.address = '',
    this.nearby = const [],
    this.checkInTime = '2:00 PM',
    this.checkOutTime = '12:00 PM',
    this.rules = const [],
    this.cancellationPolicy = '',
    this.reviews = const [],
  });

  final String id;
  final String name;
  final String location;
  final String category;
  final String imageUrl;
  final double pricePerNight;
  final double rating;
  final String description;
  final List<Amenity> amenities;

  final int reviewCount;
  final int guests;
  final int bedrooms;
  final int bathrooms;

  /// Full address shown in the Location section.
  final String address;

  /// Places close to the stay, e.g. airport, beach, market.
  final List<NearbyPlace> nearby;

  final String checkInTime;
  final String checkOutTime;

  /// House rules shown as a bullet list.
  final List<String> rules;
  final String cancellationPolicy;

  final List<Review> reviews;
}

class NearbyPlace {
  const NearbyPlace(this.name, this.distance, this.kind);

  final String name;
  final String distance;
  final NearbyKind kind;
}

enum NearbyKind { airport, beach, food, shopping, attraction, transport }

class Review {
  const Review({
    required this.author,
    required this.rating,
    required this.comment,
    required this.date,
  });

  final String author;
  final double rating;
  final String comment;
  final String date;
}

enum Amenity {
  wifi,
  pool,
  breakfast,
  parking,
  airConditioning,
  spa,
  gym,
  restaurant,
  beachAccess,
  kitchen,
  tv,
  airportShuttle,
}

extension AmenityX on Amenity {
  String get label => switch (this) {
        Amenity.wifi => 'Wi-Fi',
        Amenity.pool => 'Pool',
        Amenity.breakfast => 'Breakfast',
        Amenity.parking => 'Free parking',
        Amenity.airConditioning => 'Air conditioning',
        Amenity.spa => 'Spa',
        Amenity.gym => 'Gym',
        Amenity.restaurant => 'Restaurant',
        Amenity.beachAccess => 'Beach access',
        Amenity.kitchen => 'Kitchen',
        Amenity.tv => 'Smart TV',
        Amenity.airportShuttle => 'Airport shuttle',
      };
}
