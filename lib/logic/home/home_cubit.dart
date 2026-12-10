import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/appointment.dart';
import '../../data/repositories/health_repository.dart';
import 'home_state.dart';

/// Gestionează datele ecranului principal: încărcare asincronă,
/// căutare, filtrare, sortare și favorite.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._repository) : super(const HomeState());

  final HealthRepository _repository;

  Future<void> loadData() async {
    emit(state.copyWith(status: HomeStatus.loading, errorMessage: () => null));
    try {
      final data = await _repository.loadHealthData();
      emit(state.copyWith(
        status: data.doctors.isEmpty ? HomeStatus.empty : HomeStatus.success,
        user: data.user,
        hasUnreadNotifications: data.hasUnreadNotifications,
        searchHint: data.searchHint,
        appointment: data.appointment,
        services: data.services,
        doctors: data.doctors,
        details: data.details,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: HomeStatus.error,
        errorMessage: () => 'Could not load data: $e',
      ));
    }
  }

  void search(String query) => emit(state.copyWith(query: query));

  /// Apăsarea pe aceeași categorie o deselectează.
  void selectCategory(String categoryId) {
    final next = state.selectedCategory == categoryId ? null : categoryId;
    emit(state.copyWith(selectedCategory: () => next));
  }

  void changeSort(DoctorSort sort) => emit(state.copyWith(sort: sort));

  void clearFilters() => emit(state.copyWith(
        query: '',
        selectedCategory: () => null,
        sort: DoctorSort.none,
      ));

  void toggleFavorite(String doctorId) {
    final updated = state.doctors
        .map((d) => d.id == doctorId ? d.copyWith(isFavorite: !d.isFavorite) : d)
        .toList();
    emit(state.copyWith(doctors: updated));
  }

  void markNotificationsRead() =>
      emit(state.copyWith(hasUnreadNotifications: false));

  /// Apelat după o programare reușită din ecranul de detalii.
  void setAppointment(Appointment appointment) =>
      emit(state.copyWith(appointment: appointment));
}
