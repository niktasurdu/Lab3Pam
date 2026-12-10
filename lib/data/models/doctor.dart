import 'package:equatable/equatable.dart';

/// Un medic din lista "nearbyDoctors" a fișierului JSON.
class Doctor extends Equatable {
  const Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.category,
    required this.distance,
    required this.distanceMeters,
    required this.rating,
    required this.price,
    required this.clinic,
    required this.description,
    required this.workingHours,
    required this.avatarUrl,
    this.isFavorite = false,
  });

  final String id;
  final String name;
  final String specialty;

  /// Id-ul serviciului medical (tooth, eye, ...) folosit la filtrare.
  final String category;
  final String distance;
  final int distanceMeters;
  final double rating;
  final double price;
  final String clinic;
  final String description;
  final List<String> workingHours;
  final String avatarUrl;
  final bool isFavorite;

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id'] as String,
      name: json['name'] as String,
      specialty: json['specialty'] as String? ?? '',
      category: json['category'] as String? ?? '',
      distance: json['distance'] as String? ?? '',
      distanceMeters: (json['distanceMeters'] as num?)?.toInt() ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      price: (json['price'] as num?)?.toDouble() ?? 0,
      clinic: json['clinic'] as String? ?? '',
      description: json['description'] as String? ?? '',
      workingHours: (json['workingHours'] as List<dynamic>? ?? const [])
          .cast<String>(),
      avatarUrl: json['avatarUrl'] as String? ?? '',
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  String get formattedPrice => '\$${price.toStringAsFixed(2)}';

  Doctor copyWith({bool? isFavorite}) {
    return Doctor(
      id: id,
      name: name,
      specialty: specialty,
      category: category,
      distance: distance,
      distanceMeters: distanceMeters,
      rating: rating,
      price: price,
      clinic: clinic,
      description: description,
      workingHours: workingHours,
      avatarUrl: avatarUrl,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        specialty,
        category,
        distance,
        distanceMeters,
        rating,
        price,
        clinic,
        description,
        workingHours,
        avatarUrl,
        isFavorite,
      ];
}
