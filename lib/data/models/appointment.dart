import 'package:equatable/equatable.dart';

/// Programarea afișată pe cardul albastru din Home.
class Appointment extends Equatable {
  const Appointment({
    required this.title,
    required this.date,
    required this.time,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.doctorAvatarUrl,
  });

  final String title;
  final String date;
  final String time;
  final String doctorName;
  final String doctorSpecialty;
  final String doctorAvatarUrl;

  factory Appointment.fromJson(Map<String, dynamic> json) {
    final doctor = json['doctor'] as Map<String, dynamic>? ?? const {};
    return Appointment(
      title: json['title'] as String? ?? 'Appointment',
      date: json['date'] as String? ?? '',
      time: json['time'] as String? ?? '',
      doctorName: doctor['name'] as String? ?? '',
      doctorSpecialty: doctor['specialty'] as String? ?? '',
      doctorAvatarUrl: doctor['avatarUrl'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props =>
      [title, date, time, doctorName, doctorSpecialty, doctorAvatarUrl];
}
