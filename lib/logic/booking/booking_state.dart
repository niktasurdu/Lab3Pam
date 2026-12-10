import 'package:equatable/equatable.dart';

enum BookingStatus { idle, submitting, booked, failure }

class BookingState extends Equatable {
  const BookingState({
    required this.selectedTime,
    required this.selectedDate,
    this.status = BookingStatus.idle,
  });

  final String? selectedTime;
  final String? selectedDate;
  final BookingStatus status;

  bool get canBook =>
      selectedTime != null &&
      selectedDate != null &&
      status != BookingStatus.submitting;

  BookingState copyWith({
    String? selectedTime,
    String? selectedDate,
    BookingStatus? status,
  }) {
    return BookingState(
      selectedTime: selectedTime ?? this.selectedTime,
      selectedDate: selectedDate ?? this.selectedDate,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [selectedTime, selectedDate, status];
}
