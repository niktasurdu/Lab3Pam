import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

import '../../logic/home/home_cubit.dart';
import '../../logic/home/home_state.dart';
import '../widgets/doctor_card.dart';
import '../widgets/state_views.dart';
import 'doctor_details_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, this.onBrowse});

  /// Trece înapoi la tab-ul Home.
  final VoidCallback? onBrowse;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final cubit = context.read<HomeCubit>();
        if (state.status == HomeStatus.loading) return const LoadingView();
        if (state.status == HomeStatus.error) {
          return ErrorView(
            message: state.errorMessage ?? 'Unknown error',
            onRetry: cubit.loadData,
          );
        }

        final favorites = state.favorites;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Text('Favorite Doctors',
                  style: Theme.of(context).textTheme.titleLarge),
            ),
            Expanded(
              child: favorites.isEmpty
                  ? EmptyView(
                      icon: Icons.favorite_border,
                      title: 'No favorites yet',
                      message: 'Tap the heart on a doctor to save them here.',
                      actionLabel: onBrowse == null ? null : 'Browse doctors',
                      onAction: onBrowse,
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      itemCount: favorites.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, i) {
                        final doctor = favorites[i];
                        return DoctorCard(
                          key: ValueKey(doctor.id),
                          doctor: doctor,
                          onTap: () =>
                              DoctorDetailsScreen.open(context, doctor.id),
                          onToggleFavorite: () =>
                              cubit.toggleFavorite(doctor.id),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
