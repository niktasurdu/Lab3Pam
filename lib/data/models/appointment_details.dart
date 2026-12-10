import 'package:equatable/equatable.dart';

/// Un slot selectabil (oră sau zi) din ecranul de detalii.
class Slot extends Equatable {
  const Slot({required this.id, required this.label, this.selected = false});

  final String id;
  final String label;
  final bool selected;

  factory Slot.fromJson(Map<String, dynamic> json) {
    return Slot(
      id: json['id'] as String,
      label: json['label'] as String,
      selected: json['selected'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [id, label, selected];
}

/// Secțiunea "appointmentDetails" din JSON: texte și valori implicite
/// pentru pagina de detalii.
class AppointmentDetailsConfig extends Equatable {
  const AppointmentDetailsConfig({
    required this.title,
    required this.paymentLabel,
    required this.detailsTitle,
    required this.workingHoursTitle,
    required this.dateTitle,
    required this.dateSlots,
    required this.bookLabel,
    required this.bookEnabled,
    required this.canMessage,
    required this.canCall,
    required this.canVideoCall,
  });

  final String title;
  final String paymentLabel;
  final String detailsTitle;
  final String workingHoursTitle;
  final String dateTitle;
  final List<Slot> dateSlots;
  final String bookLabel;
  final bool bookEnabled;
  final bool canMessage;
  final bool canCall;
  final bool canVideoCall;

  factory AppointmentDetailsConfig.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> obj(String key, [Map<String, dynamic>? from]) =>
        (from ?? json)[key] as Map<String, dynamic>? ?? const {};

    final actions = obj('actions', obj('doctor'));
    final book = obj('bookAppointment', obj('actions'));

    return AppointmentDetailsConfig(
      title: json['title'] as String? ?? 'Appointment',
      paymentLabel: obj('payment')['label'] as String? ?? 'Payment',
      detailsTitle: obj('details')['title'] as String? ?? 'Details',
      workingHoursTitle:
          obj('workingHours')['title'] as String? ?? 'Working Hours',
      dateTitle: obj('date')['title'] as String? ?? 'Date',
      dateSlots: (obj('date')['slots'] as List<dynamic>? ?? const [])
          .map((e) => Slot.fromJson(e as Map<String, dynamic>))
          .toList(),
      bookLabel: book['label'] as String? ?? 'Book an Appointment',
      bookEnabled: book['enabled'] as bool? ?? true,
      canMessage: actions['message'] as bool? ?? false,
      canCall: actions['call'] as bool? ?? false,
      canVideoCall: actions['videoCall'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
        title,
        paymentLabel,
        detailsTitle,
        workingHoursTitle,
        dateTitle,
        dateSlots,
        bookLabel,
        bookEnabled,
        canMessage,
        canCall,
        canVideoCall,
      ];
}
