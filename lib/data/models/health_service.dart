import 'package:equatable/equatable.dart';

/// Categorie de servicii medicale (Tooth, Eye, Lungs, ...).
class HealthService extends Equatable {
  const HealthService({
    required this.id,
    required this.name,
    required this.iconUrl,
  });

  final String id;
  final String name;
  final String iconUrl;

  factory HealthService.fromJson(Map<String, dynamic> json) {
    return HealthService(
      id: json['id'] as String,
      name: json['name'] as String,
      iconUrl: json['iconUrl'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [id, name, iconUrl];
}
