import 'package:equatable/equatable.dart';

import '../../data/models/appointment.dart';
import '../../data/models/appointment_details.dart';
import '../../data/models/doctor.dart';
import '../../data/models/health_service.dart';
import '../../data/models/user_profile.dart';

/// Principalele stări ale ecranului.
enum HomeStatus { loading, success, empty, error }

enum DoctorSort {
  none('Default'),
  nameAsc('Name (A-Z)'),
  ratingDesc('Top rated'),
  distanceAsc('Nearest'),
  priceAsc('Lowest price'),
  priceDesc('Highest price');

  const DoctorSort(this.label);
  final String label;
}

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.loading,
    this.user,
    this.hasUnreadNotifications = false,
    this.searchHint = 'Search',
    this.appointment,
    this.services = const [],
    this.doctors = const [],
    this.details,
    this.query = '',
    this.selectedCategory,
    this.sort = DoctorSort.none,
    this.errorMessage,
  });

  final HomeStatus status;
  final UserProfile? user;
  final bool hasUnreadNotifications;
  final String searchHint;
  final Appointment? appointment;
  final List<HealthService> services;

  /// Lista completă, așa cum a fost încărcată (plus starea de favorit).
  final List<Doctor> doctors;
  final AppointmentDetailsConfig? details;
  final String query;
  final String? selectedCategory;
  final DoctorSort sort;
  final String? errorMessage;

  bool get hasActiveFilters =>
      query.trim().isNotEmpty || selectedCategory != null;

  List<Doctor> get favorites => doctors.where((d) => d.isFavorite).toList();

  Doctor? doctorById(String id) {
    for (final d in doctors) {
      if (d.id == id) return d;
    }
    return null;
  }

  /// Lista afișată: căutare + filtrare pe categorie + sortare.
  List<Doctor> get visibleDoctors {
    final q = query.trim().toLowerCase();
    final result = doctors.where((d) {
      final matchesCategory =
          selectedCategory == null || d.category == selectedCategory;
      final matchesQuery = q.isEmpty ||
          d.name.toLowerCase().contains(q) ||
          d.specialty.toLowerCase().contains(q) ||
          d.clinic.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();

    switch (sort) {
      case DoctorSort.none:
        break;
      case DoctorSort.nameAsc:
        result.sort((a, b) => _stripTitle(a.name).compareTo(_stripTitle(b.name)));
      case DoctorSort.ratingDesc:
        result.sort((a, b) => b.rating.compareTo(a.rating));
      case DoctorSort.distanceAsc:
        result.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
      case DoctorSort.priceAsc:
        result.sort((a, b) => a.price.compareTo(b.price));
      case DoctorSort.priceDesc:
        result.sort((a, b) => b.price.compareTo(a.price));
    }
    return result;
  }

  static String _stripTitle(String name) =>
      name.replaceFirst(RegExp(r'^Dr\.\s*'), '').toLowerCase();

  HomeState copyWith({
    HomeStatus? status,
    UserProfile? user,
    bool? hasUnreadNotifications,
    String? searchHint,
    Appointment? appointment,
    List<HealthService>? services,
    List<Doctor>? doctors,
    AppointmentDetailsConfig? details,
    String? query,
    String? Function()? selectedCategory,
    DoctorSort? sort,
    String? Function()? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      user: user ?? this.user,
      hasUnreadNotifications:
          hasUnreadNotifications ?? this.hasUnreadNotifications,
      searchHint: searchHint ?? this.searchHint,
      appointment: appointment ?? this.appointment,
      services: services ?? this.services,
      doctors: doctors ?? this.doctors,
      details: details ?? this.details,
      query: query ?? this.query,
      selectedCategory:
          selectedCategory != null ? selectedCategory() : this.selectedCategory,
      sort: sort ?? this.sort,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        status,
        user,
        hasUnreadNotifications,
        searchHint,
        appointment,
        services,
        doctors,
        details,
        query,
        selectedCategory,
        sort,
        errorMessage,
      ];
}
