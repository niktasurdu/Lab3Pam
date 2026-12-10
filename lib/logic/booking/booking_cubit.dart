import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/appointment.dart';
import '../../data/models/doctor.dart';
import 'booking_state.dart';

/// Starea locală a ecranului de detalii: ora/ziua selectată și
/// trimiterea (asincronă) a programării.
class BookingCubit extends Cubit<BookingState> {
  BookingCubit({
    required this.doctor,
    String? initialTime,
    String? initialDate,
    this.submitDelay = const Duration(milliseconds: 800),
  }) : super(BookingState(selectedTime: initialTime, selectedDate: initialDate));

  final Doctor doctor;
  final Duration submitDelay;

  void selectTime(String time) =>
      emit(state.copyWith(selectedTime: time, status: BookingStatus.idle));

  void selectDate(String date) =>
      emit(state.copyWith(selectedDate: date, status: BookingStatus.idle));

  /// Simulează trimiterea programării către un server.
  Future<Appointment?> book() async {
    if (!state.canBook) return null;
    emit(state.copyWith(status: BookingStatus.submitting));
    try {
      await Future<void>.delayed(submitDelay);
      emit(state.copyWith(status: BookingStatus.booked));
      return Appointment(
        title: 'Appointment',
        date: state.selectedDate!,
        time: state.selectedTime!,
        doctorName: doctor.name,
        doctorSpecialty: doctor.specialty,
        doctorAvatarUrl: doctor.avatarUrl,
      );
    } catch (_) {
      emit(state.copyWith(status: BookingStatus.failure));
      return null;
    }
  }
}
