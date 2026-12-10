import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

import '../../logic/home/home_cubit.dart';
import '../../logic/home/home_state.dart';
import '../widgets/appointment_card.dart';
import '../widgets/doctor_card.dart';
import '../widgets/network_avatar.dart';
import '../widgets/round_icon_button.dart';
import '../widgets/search_field.dart';
import '../widgets/section_header.dart';
import '../widgets/service_tile.dart';
import '../widgets/sort_menu_button.dart';
import '../widgets/state_views.dart';
import 'doctor_details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final cubit = context.read<HomeCubit>();
        return switch (state.status) {
          HomeStatus.loading => const LoadingView(),
          HomeStatus.error => ErrorView(
              message: state.errorMessage ?? 'Unknown error',
              onRetry: cubit.loadData,
            ),
          HomeStatus.empty => EmptyView(
              icon: Icons.medical_information_outlined,
              title: 'No doctors yet',
              message: 'The data file does not contain any doctors.',
              actionLabel: 'Reload',
              onAction: cubit.loadData,
            ),
          HomeStatus.success => _HomeContent(state: state),
        };
      },
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    final doctors = state.visibleDoctors;
    final user = state.user;

    return RefreshIndicator(
      onRefresh: cubit.loadData,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            sliver: SliverList.list(
              children: [
                // Header
                Row(
                  children: [
                    if (user != null)
                      NetworkAvatar(url: user.avatarUrl, name: user.name, size: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user?.greeting ?? 'Hi',
                              style: Theme.of(context).textTheme.titleLarge),
                          Text(user?.subtitle ?? '',
                              style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    RoundIconButton(
                      icon: Icons.notifications_none,
                      tooltip: 'Notifications',
                      showBadge: state.hasUnreadNotifications,
                      onPressed: () {
                        cubit.markNotificationsRead();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('No new notifications')),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                SearchField(
                  hint: state.searchHint,
                  initialValue: state.query,
                  onChanged: cubit.search,
                ),
                if (state.appointment != null) ...[
                  const SizedBox(height: 20),
                  AppointmentCard(appointment: state.appointment!),
                ],
                const SizedBox(height: 20),
                SectionHeader(
                  title: 'Health Services',
                  actionLabel: state.selectedCategory != null ? 'Show all' : null,
                  onAction: () => cubit.selectCategory(state.selectedCategory!),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 92,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: state.services.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final service = state.services[i];
                      return ServiceTile(
                        service: service,
                        selected: service.id == state.selectedCategory,
                        onTap: () => cubit.selectCategory(service.id),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                SectionHeader(
                  title: 'Nearby Doctors (${doctors.length})',
                  trailing: SortMenuButton(
                    current: state.sort,
                    onSelected: cubit.changeSort,
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          if (doctors.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyView(
                title: 'No doctors found',
                message: 'Try another search term or category.',
                actionLabel: 'Clear filters',
                onAction: cubit.clearFilters,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverList.separated(
                itemCount: doctors.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final doctor = doctors[i];
                  return DoctorCard(
                    doctor: doctor,
                    onTap: () => DoctorDetailsScreen.open(context, doctor.id),
                    onToggleFavorite: () => cubit.toggleFavorite(doctor.id),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
