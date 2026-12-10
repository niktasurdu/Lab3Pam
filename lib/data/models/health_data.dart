import 'package:equatable/equatable.dart';

import 'appointment.dart';
import 'appointment_details.dart';
import 'doctor.dart';
import 'health_service.dart';
import 'user_profile.dart';

/// Tot conținutul fișierului assets/data/health_data.json, parsat în modele.
class HealthData extends Equatable {
  const HealthData({
    required this.user,
    required this.hasUnreadNotifications,
    required this.searchHint,
    required this.appointment,
    required this.services,
    required this.doctors,
    required this.details,
  });

  final UserProfile user;
  final bool hasUnreadNotifications;
  final String searchHint;
  final Appointment? appointment;
  final List<HealthService> services;
  final List<Doctor> doctors;
  final AppointmentDetailsConfig details;

  factory HealthData.fromJson(Map<String, dynamic> json) {
    final home = json['homeScreen'] as Map<String, dynamic>?;
    if (home == null) {
      throw const FormatException('Lipsește secțiunea "homeScreen" din JSON.');
    }
    final appointmentJson = home['appointment'] as Map<String, dynamic>?;

    return HealthData(
      user: UserProfile.fromJson(
          home['user'] as Map<String, dynamic>? ?? const {}),
      hasUnreadNotifications:
          (home['notifications'] as Map<String, dynamic>?)?['hasUnread']
                  as bool? ??
              false,
      searchHint:
          (home['search'] as Map<String, dynamic>?)?['hint'] as String? ??
              'Search',
      appointment:
          appointmentJson == null ? null : Appointment.fromJson(appointmentJson),
      services: (home['healthServices'] as List<dynamic>? ?? const [])
          .map((e) => HealthService.fromJson(e as Map<String, dynamic>))
          .toList(),
      doctors: (home['nearbyDoctors'] as List<dynamic>? ?? const [])
          .map((e) => Doctor.fromJson(e as Map<String, dynamic>))
          .toList(),
      details: AppointmentDetailsConfig.fromJson(
          json['appointmentDetails'] as Map<String, dynamic>? ?? const {}),
    );
  }

  @override
  List<Object?> get props => [
        user,
        hasUnreadNotifications,
        searchHint,
        appointment,
        services,
        doctors,
        details,
      ];
}
