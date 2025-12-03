class WaterStation {
  final String id;
  final String stationName;
  final String location;
  final String? contactNumber;
  final double pricePerGallon;
  final double? price5Gallon;
  final double? priceSlim;
  final double? priceRound;
  final int availableGallons;
  final String? description;
  final String? operatingHours;
  final String stationType;
  final String? imageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  WaterStation({
    required this.id,
    required this.stationName,
    required this.location,
    this.contactNumber,
    required this.pricePerGallon,
    this.price5Gallon,
    this.priceSlim,
    this.priceRound,
    required this.availableGallons,
    this.description,
    this.operatingHours,
    this.stationType = 'Refilling',
    this.imageUrl,
    required this.createdAt,
    required this.updatedAt,
  });

  factory WaterStation.fromJson(Map<String, dynamic> json) {
    return WaterStation(
      id: json['id'],
      stationName: json['station_name'],
      location: json['location'],
      contactNumber: json['contact_number'],
      pricePerGallon: (json['price_per_gallon'] ?? 0).toDouble(),
      price5Gallon: json['price_5gallon'] != null ? (json['price_5gallon']).toDouble() : null,
      priceSlim: json['price_slim'] != null ? (json['price_slim']).toDouble() : null,
      priceRound: json['price_round'] != null ? (json['price_round']).toDouble() : null,
      availableGallons: json['available_gallons'] ?? 0,
      description: json['description'],
      operatingHours: json['operating_hours'],
      stationType: json['station_type'] ?? 'Refilling',
      imageUrl: json['image_url'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'station_name': stationName,
      'location': location,
      'contact_number': contactNumber,
      'price_per_gallon': pricePerGallon,
      'price_5gallon': price5Gallon,
      'price_slim': priceSlim,
      'price_round': priceRound,
      'available_gallons': availableGallons,
      'description': description,
      'operating_hours': operatingHours,
      'station_type': stationType,
      'image_url': imageUrl,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  WaterStation copyWith({
    String? id,
    String? stationName,
    String? location,
    String? contactNumber,
    double? pricePerGallon,
    double? price5Gallon,
    double? priceSlim,
    double? priceRound,
    int? availableGallons,
    String? description,
    String? operatingHours,
    String? stationType,
    String? imageUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WaterStation(
      id: id ?? this.id,
      stationName: stationName ?? this.stationName,
      location: location ?? this.location,
      contactNumber: contactNumber ?? this.contactNumber,
      pricePerGallon: pricePerGallon ?? this.pricePerGallon,
      price5Gallon: price5Gallon ?? this.price5Gallon,
      priceSlim: priceSlim ?? this.priceSlim,
      priceRound: priceRound ?? this.priceRound,
      availableGallons: availableGallons ?? this.availableGallons,
      description: description ?? this.description,
      operatingHours: operatingHours ?? this.operatingHours,
      stationType: stationType ?? this.stationType,
      imageUrl: imageUrl ?? this.imageUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isLowStock => availableGallons < 1000;
  
  String get formattedPrice => '₱${pricePerGallon.toStringAsFixed(2)}';
}
