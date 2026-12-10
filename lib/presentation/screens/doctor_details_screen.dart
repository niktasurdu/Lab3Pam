import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../data/models/appointment_details.dart';
import '../../data/models/doctor.dart';
import '../../logic/booking/booking_cubit.dart';
import '../../logic/booking/booking_state.dart';
import '../../logic/home/home_cubit.dart';
import '../../logic/home/home_state.dart';
import '../widgets/favorite_button.dart';
import '../widgets/network_avatar.dart';
import '../widgets/round_icon_button.dart';
import '../widgets/slot_chip.dart';
import '../widgets/state_views.dart';

/// Pagina de detalii a unui medic + programare.
class DoctorDetailsScreen extends StatelessWidget {
  const DoctorDetailsScreen({super.key, required this.doctorId});

  final String doctorId;

  /// Navigare către detalii. HomeCubit e deja furnizat deasupra
  /// Navigator-ului, deci e accesibil și pe ruta nouă.
  static Future<void> open(BuildContext context, String doctorId) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DoctorDetailsScreen(doctorId: doctorId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ascultăm doar medicul curent, ca butonul de favorit să fie actualizat.
    return BlocSelector<HomeCubit, HomeState, (Doctor?, AppointmentDetailsConfig?)>(
      selector: (state) => (state.doctorById(doctorId), state.details),
      builder: (context, data) {
        final (doctor, config) = data;
        if (doctor == null || config == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const EmptyView(
              title: 'Doctor not found',
              message: 'This doctor is no longer available.',
            ),
          );
        }

        final initialDate = config.dateSlots
                .where((s) => s.selected)
                .map((s) => s.label)
                .firstOrNull ??
            config.dateSlots.firstOrNull?.label;

        return BlocProvider(
          create: (_) => BookingCubit(
            doctor: doctor,
            initialTime: doctor.workingHours.firstOrNull,
            initialDate: initialDate,
          ),
          child: _DetailsView(doctor: doctor, config: config),
        );
      },
    );
  }
}

class _DetailsView extends StatelessWidget {
  const _DetailsView({required this.doctor, required this.config});

  final Doctor doctor;
  final AppointmentDetailsConfig config;

  void _comingSoon(BuildContext context, String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$action with ${doctor.name} is not available in this demo')),
    );
  }

  Future<void> _book(BuildContext context) async {
    final homeCubit = context.read<HomeCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final appointment = await context.read<BookingCubit>().book();
    if (appointment == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Booking failed, please try again')),
      );
      return;
    }
    homeCubit.setAppointment(appointment);
    messenger.showSnackBar(SnackBar(
      content: Text(
          'Booked ${doctor.name} on ${appointment.date} at ${appointment.time}'),
    ));
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final homeCubit = context.read<HomeCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(config.title),
        actions: [
          FavoriteButton(
            isFavorite: doctor.isFavorite,
            onPressed: () => homeCubit.toggleFavorite(doctor.id),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          // Doctor header
          Center(
            child: Hero(
              tag: 'doctor-avatar-${doctor.id}',
              child: NetworkAvatar(
                url: doctor.avatarUrl,
                name: doctor.name,
                size: 120,
                radius: 28,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Center(child: Text(doctor.name, style: textTheme.titleLarge)),
          const SizedBox(height: 4),
          Center(
            child: Text('${doctor.specialty} • ${doctor.clinic}',
                style: textTheme.bodySmall, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.star_rounded, color: AppColors.star, size: 18),
              const SizedBox(width: 4),
              Text(doctor.rating.toStringAsFixed(1),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(width: 12),
              const Icon(Icons.location_on_outlined,
                  size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 2),
              Flexible(
                child: Text(doctor.distance,
                    style: textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (config.canMessage)
                RoundIconButton(
                  icon: Icons.chat_bubble_outline,
                  tooltip: 'Message',
                  filled: true,
                  onPressed: () => _comingSoon(context, 'Messaging'),
                ),
              const SizedBox(width: 16),
              if (config.canCall)
                RoundIconButton(
                  icon: Icons.call_outlined,
                  tooltip: 'Call',
                  filled: true,
                  onPressed: () => _comingSoon(context, 'Calling'),
                ),
              const SizedBox(width: 16),
              if (config.canVideoCall)
                RoundIconButton(
                  icon: Icons.videocam_outlined,
                  tooltip: 'Video call',
                  filled: true,
                  onPressed: () => _comingSoon(context, 'Video call'),
                ),
            ],
          ),
          const SizedBox(height: 20),

          // Payment
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.payments_outlined, color: AppColors.primary),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(config.paymentLabel,
                        style: textTheme.titleMedium)),
                Text(
                  doctor.formattedPrice,
                  style: textTheme.titleMedium
                      ?.copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Details
          Text(config.detailsTitle, style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(doctor.description,
              style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary, height: 1.5)),
          const SizedBox(height: 20),

          BlocBuilder<BookingCubit, BookingState>(
            builder: (context, booking) {
              final cubit = context.read<BookingCubit>();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SlotSelector(
                    title: config.workingHoursTitle,
                    slots: doctor.workingHours,
                    selected: booking.selectedTime,
                    onSelected: cubit.selectTime,
                  ),
                  const SizedBox(height: 20),
                  SlotSelector(
                    title: config.dateTitle,
                    slots: config.dateSlots.map((s) => s.label).toList(),
                    selected: booking.selectedDate,
                    onSelected: cubit.selectDate,
                  ),
                ],
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: BlocBuilder<BookingCubit, BookingState>(
          builder: (context, booking) {
            final submitting = booking.status == BookingStatus.submitting;
            return SizedBox(
              height: 54,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: config.bookEnabled && booking.canBook
                    ? () => _book(context)
                    : null,
                child: submitting
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.5, color: Colors.white),
                      )
                    : Text(config.bookLabel,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600)),
              ),
            );
          },
        ),
      ),
    );
  }
}
